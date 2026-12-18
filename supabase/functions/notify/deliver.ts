import { JWT } from "npm:google-auth-library@10";

import { formatDate, formatPeriod, formatTime, mapUrl, placeLabel, templatesFor } from "./messages.ts";

export type Notification = {
  id: number;
  event:
    | "pickup_started"
    | "pickup_requested"
    | "pickup_cancelled"
    | "driver_arrived"
    | "arrival_cancelled"
    | "leave_requested"
    | "leave_cancelled"
    | "rest_marked"
    | "rest_cancelled";
  channel: "whatsapp" | "push";
  payload: Record<string, unknown>;
  attempts: number;
  recipient_name: string;
  recipient_language: string;
  whatsapp_number: string | null;
  push_tokens: string[];
};

export type Outcome = {
  result: "sent" | "skipped" | "failed" | "retry";
  error?: string;
  invalidTokens?: string[];
};

type ServiceAccount = {
  project_id: string;
  client_email: string;
  private_key: string;
};

const STALE_PICKUP_MINUTES = 30;
const REQUEST_TIMEOUT_MS = 15_000;

export function env(name: string): string {
  const value = Deno.env.get(name);
  if (!value) {
    throw new Error(`missing env ${name}`);
  }
  return value;
}

function timeZone(): string {
  return Deno.env.get("APP_TIMEZONE") ?? "Asia/Jakarta";
}

export function supabaseSecretKey(): string {
  const raw = Deno.env.get("SUPABASE_SECRET_KEYS");
  if (raw) {
    try {
      const keys = JSON.parse(raw) as Record<string, string>;
      if (keys.default) {
        return keys.default;
      }
    } catch {
      return env("SUPABASE_SERVICE_ROLE_KEY");
    }
  }
  return env("SUPABASE_SERVICE_ROLE_KEY");
}

export function safeEqual(a: string, b: string): boolean {
  const left = new TextEncoder().encode(a);
  const right = new TextEncoder().encode(b);
  let diff = left.length ^ right.length;
  for (let i = 0; i < Math.max(left.length, right.length); i++) {
    diff |= (left[i] ?? 0) ^ (right[i] ?? 0);
  }
  return diff === 0;
}

function text(value: unknown): string {
  return typeof value === "string" ? value : "";
}

export async function sendWhatsApp(target: string, message: string): Promise<Outcome> {
  const form = new FormData();
  form.set("target", target);
  form.set("message", message);
  const response = await fetch("https://api.fonnte.com/send", {
    method: "POST",
    headers: { Authorization: env("FONNTE_TOKEN") },
    body: form,
    signal: AbortSignal.timeout(REQUEST_TIMEOUT_MS),
  });
  let data: Record<string, unknown> = {};
  try {
    data = await response.json();
  } catch {
    data = {};
  }
  if (response.ok && (data.status === true || data.Status === true)) {
    return { result: "sent" };
  }
  const reason = text(data.reason) || text(data.detail) || `http ${response.status}`;
  const permanent = /token invalid|target invalid|insufficient quota|devices must belong|input invalid/i
    .test(reason);
  return { result: permanent ? "failed" : "retry", error: `fonnte: ${reason}` };
}

let cachedAccessToken: { value: string; expiresAt: number } | null = null;

function serviceAccount(): ServiceAccount {
  return JSON.parse(env("FIREBASE_SERVICE_ACCOUNT")) as ServiceAccount;
}

async function fcmAccessToken(account: ServiceAccount): Promise<string> {
  if (cachedAccessToken && cachedAccessToken.expiresAt > Date.now() + 60_000) {
    return cachedAccessToken.value;
  }
  const client = new JWT({
    email: account.client_email,
    key: account.private_key,
    scopes: ["https://www.googleapis.com/auth/firebase.messaging"],
  });
  const tokens = await client.authorize();
  if (!tokens.access_token) {
    throw new Error("firebase: no access token");
  }
  cachedAccessToken = {
    value: tokens.access_token,
    expiresAt: tokens.expiry_date ?? Date.now() + 50 * 60_000,
  };
  return cachedAccessToken.value;
}

async function sendPush(
  targets: string[],
  title: string,
  body: string,
  data: Record<string, string>,
): Promise<Outcome> {
  const account = serviceAccount();
  const accessToken = await fcmAccessToken(account);
  const invalidTokens: string[] = [];
  const errors: string[] = [];
  let sent = 0;
  let retryable = false;
  for (const token of targets) {
    const response = await fetch(
      `https://fcm.googleapis.com/v1/projects/${account.project_id}/messages:send`,
      {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          Authorization: `Bearer ${accessToken}`,
        },
        body: JSON.stringify({
          message: {
            token,
            notification: { title, body },
            data,
            android: {
              priority: "HIGH",
              notification: { channel_id: "pickup_requests" },
            },
          },
        }),
        signal: AbortSignal.timeout(REQUEST_TIMEOUT_MS),
      },
    );
    if (response.ok) {
      sent++;
      continue;
    }
    const detail = await response.text();
    errors.push(`fcm ${response.status} ${token.slice(0, 6)}: ${detail.slice(0, 300)}`);
    if (response.status === 404 || /UNREGISTERED|registration-token-not-registered/.test(detail)) {
      invalidTokens.push(token);
    } else {
      retryable ||= response.status === 429 || response.status >= 500;
    }
  }
  if (sent > 0) {
    return { result: "sent", invalidTokens, error: errors.join("; ") || undefined };
  }
  if (retryable) {
    return { result: "retry", invalidTokens, error: errors.join("; ") };
  }
  return {
    result: "failed",
    invalidTokens,
    error: errors.join("; ") || "all push tokens invalid",
  };
}

function leaveMessage(
  notification: Notification,
  language: string,
): { title: string; body: string } | null {
  if (notification.event !== "leave_requested" && notification.event !== "leave_cancelled") {
    return null;
  }
  const t = templatesFor(language);
  const payload = notification.payload;
  const type = text(payload[`leave_type_name_${language}`]) || text(payload.leave_type_name_en);
  const period = formatPeriod(text(payload.start_date), text(payload.end_date), language);
  const driver = text(payload.driver_name);
  if (notification.event === "leave_requested") {
    const days = typeof payload.day_count === "number" ? payload.day_count : null;
    const lines = [t.leaveRequested(driver, type, period, days)];
    const reason = text(payload.reason);
    if (reason) {
      lines.push(t.reason(reason));
    }
    const garageUrl = Deno.env.get("GARAGE_URL")?.trim();
    if (payload.has_attachment === true && garageUrl) {
      lines.push(t.seeDetails(garageUrl));
    }
    return { title: t.leaveRequestedTitle, body: lines.join("\n") };
  }
  const lines = [
    payload.cancelled_by_driver === true
      ? t.leaveCancelledByDriver(driver, type, period)
      : t.leaveCancelledForDriver(text(payload.cancelled_by_name), type, period),
  ];
  const reason = text(payload.cancel_reason);
  if (reason) {
    lines.push(t.reason(reason));
  }
  return { title: t.leaveCancelledTitle, body: lines.join("\n") };
}

function restMessage(
  notification: Notification,
  language: string,
): { title: string; body: string } | null {
  if (notification.event !== "rest_marked" && notification.event !== "rest_cancelled") {
    return null;
  }
  const t = templatesFor(language);
  const driver = text(notification.payload.driver_name);
  const date = formatDate(text(notification.payload.rest_date), language);
  return notification.event === "rest_marked"
    ? { title: t.restMarkedTitle, body: t.restMarked(driver, date) }
    : { title: t.restCancelledTitle, body: t.restCancelled(driver, date) };
}

export async function deliver(notification: Notification): Promise<Outcome> {
  const t = templatesFor(notification.recipient_language);
  const language = notification.recipient_language || "en";
  const payload = notification.payload;

  const rest = restMessage(notification, language);
  if (rest) {
    if (notification.channel === "whatsapp") {
      if (!notification.whatsapp_number) {
        return { result: "skipped", error: "no whatsapp number" };
      }
      return await sendWhatsApp(notification.whatsapp_number, `Chauffy: ${rest.body}`);
    }
    if (notification.push_tokens.length === 0) {
      return { result: "skipped", error: "no push token" };
    }
    return await sendPush(notification.push_tokens, rest.title, rest.body, {
      event: notification.event,
      rest_id: text(payload.rest_id),
    });
  }

  const leave = leaveMessage(notification, language);
  if (leave) {
    if (notification.channel === "whatsapp") {
      if (!notification.whatsapp_number) {
        return { result: "skipped", error: "no whatsapp number" };
      }
      return await sendWhatsApp(notification.whatsapp_number, `Chauffy: ${leave.body}`);
    }
    if (notification.push_tokens.length === 0) {
      return { result: "skipped", error: "no push token" };
    }
    return await sendPush(notification.push_tokens, leave.title, leave.body, {
      event: notification.event,
      leave_request_id: text(payload.leave_request_id),
    });
  }

  const driverEvent = notification.event === "driver_arrived"
    ? { at: text(payload.arrived_at), message: t.driverArrived }
    : notification.event === "arrival_cancelled"
    ? { at: text(payload.cancelled_at), message: t.arrivalCancelled }
    : notification.event === "pickup_started"
    ? { at: text(payload.start_at), message: t.pickupStarted }
    : null;
  if (driverEvent) {
    const ageMinutes = (Date.now() - new Date(driverEvent.at).getTime()) / 60_000;
    if (payload.is_offline === true || !(ageMinutes <= STALE_PICKUP_MINUTES)) {
      return { result: "skipped", error: "stale pickup" };
    }
  }

  if (notification.channel === "whatsapp") {
    if (!notification.whatsapp_number) {
      return { result: "skipped", error: "no whatsapp number" };
    }
    if (!driverEvent) {
      return { result: "skipped", error: `unsupported whatsapp event ${notification.event}` };
    }
    const time = formatTime(driverEvent.at, language, timeZone());
    const place = notification.event === "driver_arrived"
      ? placeLabel(payload.place_name, payload.lat, payload.lng)
      : undefined;
    const lines = [driverEvent.message(text(payload.driver_name), time, place)];
    if (notification.event !== "arrival_cancelled" && typeof payload.lat === "number" && typeof payload.lng === "number") {
      lines.push(t.location(mapUrl(payload.lat, payload.lng)));
    }
    return await sendWhatsApp(notification.whatsapp_number, lines.join("\n"));
  }

  if (notification.push_tokens.length === 0) {
    return { result: "skipped", error: "no push token" };
  }
  if (notification.event === "driver_arrived") {
    const at = text(payload.arrived_at);
    return await sendPush(
      notification.push_tokens,
      t.driverArrivedTitle,
      t.driverArrivedBody(
        text(payload.driver_name),
        formatTime(at, language, timeZone()),
        placeLabel(payload.place_name, payload.lat, payload.lng),
      ),
      {
        event: notification.event,
        arrival_id: text(payload.arrival_id),
        request_id: text(payload.request_id),
      },
    );
  }
  if (notification.event === "arrival_cancelled") {
    return await sendPush(
      notification.push_tokens,
      t.arrivalCancelledTitle,
      t.arrivalCancelledBody(text(payload.driver_name), formatTime(text(payload.cancelled_at), language, timeZone())),
      {
        event: notification.event,
        arrival_id: text(payload.arrival_id),
        request_id: text(payload.request_id),
      },
    );
  }
  const requester = text(payload.requester_name);
  const data = { event: notification.event, request_id: text(payload.request_id) };
  if (notification.event === "pickup_requested") {
    const body = [t.pickupRequestedBody(requester, formatTime(text(payload.created_at), language, timeZone()))];
    const note = text(payload.note);
    if (note) {
      body.push(t.note(note));
    }
    return await sendPush(notification.push_tokens, t.pickupRequestedTitle, body.join("\n"), data);
  }
  if (notification.event === "pickup_cancelled") {
    return await sendPush(
      notification.push_tokens,
      t.pickupCancelledTitle,
      t.pickupCancelledBody(requester),
      data,
    );
  }
  return { result: "skipped", error: `unsupported push event ${notification.event}` };
}
