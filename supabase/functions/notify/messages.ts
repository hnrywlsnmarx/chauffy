export type Language = "en" | "id" | "it";

type Templates = {
  pickupStarted: (driver: string, time: string) => string;
  location: (url: string) => string;
  pickupRequestedTitle: string;
  pickupRequestedBody: (requester: string, time: string) => string;
  pickupCancelledTitle: string;
  pickupCancelledBody: (requester: string) => string;
  note: (note: string) => string;
};

const templates: Record<Language, Templates> = {
  en: {
    pickupStarted: (driver, time) => `Chauffy: ${driver} picked you up at ${time}.`,
    location: (url) => `Location: ${url}`,
    pickupRequestedTitle: "Pickup requested",
    pickupRequestedBody: (requester, time) => `${requester} requested a pickup at ${time}.`,
    pickupCancelledTitle: "Pickup request cancelled",
    pickupCancelledBody: (requester) => `${requester} cancelled the pickup request.`,
    note: (note) => `Note: ${note}`,
  },
  id: {
    pickupStarted: (driver, time) => `Chauffy: ${driver} sudah menjemput Anda pukul ${time}.`,
    location: (url) => `Lokasi: ${url}`,
    pickupRequestedTitle: "Ada permintaan jemput",
    pickupRequestedBody: (requester, time) => `${requester} minta dijemput pukul ${time}.`,
    pickupCancelledTitle: "Permintaan jemput dibatalkan",
    pickupCancelledBody: (requester) => `${requester} membatalkan permintaan jemput.`,
    note: (note) => `Catatan: ${note}`,
  },
  it: {
    pickupStarted: (driver, time) => `Chauffy: ${driver} ti ha preso alle ${time}.`,
    location: (url) => `Posizione: ${url}`,
    pickupRequestedTitle: "Ritiro richiesto",
    pickupRequestedBody: (requester, time) => `${requester} ha richiesto un ritiro alle ${time}.`,
    pickupCancelledTitle: "Richiesta di ritiro annullata",
    pickupCancelledBody: (requester) => `${requester} ha annullato la richiesta di ritiro.`,
    note: (note) => `Nota: ${note}`,
  },
};

export function templatesFor(language: string | null | undefined): Templates {
  return templates[(language ?? "en") as Language] ?? templates.en;
}

export function formatTime(iso: string, language: string, timeZone: string): string {
  return new Intl.DateTimeFormat(language, {
    hour: "2-digit",
    minute: "2-digit",
    hour12: false,
    timeZone,
  }).format(new Date(iso));
}

export function mapUrl(lat: number, lng: number): string {
  return `https://www.openstreetmap.org/?mlat=${lat}&mlon=${lng}#map=17/${lat}/${lng}`;
}
