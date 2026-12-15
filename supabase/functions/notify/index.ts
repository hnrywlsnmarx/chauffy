import { createClient } from "npm:@supabase/supabase-js@2";

import { deliver, env, type Notification, type Outcome, safeEqual, supabaseSecretKey } from "./deliver.ts";

Deno.serve(async (request) => {
  if (request.method !== "POST") {
    return new Response("method not allowed", { status: 405 });
  }
  if (!safeEqual(request.headers.get("x-notify-secret") ?? "", env("NOTIFY_SECRET"))) {
    return new Response("unauthorized", { status: 401 });
  }

  let ids: number[] | null = null;
  try {
    const body = await request.json();
    if (Array.isArray(body?.ids)) {
      ids = body.ids.filter((value: unknown) => Number.isInteger(value));
    }
  } catch {
    ids = null;
  }

  const supabase = createClient(env("SUPABASE_URL"), supabaseSecretKey(), {
    auth: { persistSession: false, autoRefreshToken: false },
  });

  const { data, error } = await supabase.rpc("claim_notifications", {
    p_ids: ids,
    p_limit: 20,
  });
  if (error) {
    return Response.json({ error: error.message }, { status: 500 });
  }

  const processed = [];
  for (const notification of (data ?? []) as Notification[]) {
    let outcome: Outcome;
    try {
      outcome = await deliver(notification);
    } catch (cause) {
      outcome = { result: "retry", error: String(cause).slice(0, 500) };
    }
    const { error: completeError } = await supabase.rpc("complete_notification", {
      p_id: notification.id,
      p_result: outcome.result,
      p_error: outcome.error ?? null,
      p_invalid_tokens: outcome.invalidTokens?.length ? outcome.invalidTokens : null,
    });
    processed.push({
      id: notification.id,
      result: outcome.result,
      error: outcome.error,
      completeError: completeError?.message,
    });
  }

  return Response.json({ processed });
});
