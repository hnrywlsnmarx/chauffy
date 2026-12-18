export type Language = "en" | "id" | "it";

type Templates = {
  pickupStarted: (driver: string, time: string) => string;
  driverArrived: (driver: string, time: string, place?: string) => string;
  driverArrivedTitle: string;
  driverArrivedBody: (driver: string, time: string, place?: string) => string;
  arrivalCancelled: (driver: string, time: string) => string;
  arrivalCancelledTitle: string;
  arrivalCancelledBody: (driver: string, time: string) => string;
  location: (url: string) => string;
  pickupRequestedTitle: string;
  pickupRequestedBody: (requester: string, time: string) => string;
  pickupCancelledTitle: string;
  pickupCancelledBody: (requester: string) => string;
  note: (note: string) => string;
  leaveRequestedTitle: string;
  leaveRequested: (driver: string, type: string, period: string, days: number | null) => string;
  seeDetails: (url: string) => string;
  leaveCancelledTitle: string;
  leaveCancelledByDriver: (driver: string, type: string, period: string) => string;
  leaveCancelledForDriver: (by: string, type: string, period: string) => string;
  reason: (reason: string) => string;
  restMarkedTitle: string;
  restMarked: (driver: string, date: string) => string;
  restCancelledTitle: string;
  restCancelled: (driver: string, date: string) => string;
};

const templates: Record<Language, Templates> = {
  en: {
    pickupStarted: (driver, time) => `Chauffy: ${driver} picked you up at ${time}.`,
    driverArrived: (driver, time, place) =>
      place
        ? `Chauffy: ${driver} has arrived at the pickup point (${place}) - (${time}).`
        : `Chauffy: ${driver} has arrived at the pickup point (${time}).`,
    driverArrivedTitle: "Your driver has arrived",
    driverArrivedBody: (driver, time, place) =>
      place
        ? `${driver} arrived at the pickup point (${place}) at ${time}.`
        : `${driver} arrived at the pickup point at ${time}.`,
    arrivalCancelled: (driver, time) => `Chauffy: ${driver} cancelled the arrival at the pickup point (${time}).`,
    arrivalCancelledTitle: "Driver arrival cancelled",
    arrivalCancelledBody: (driver, time) => `${driver} cancelled the arrival at the pickup point at ${time}.`,
    location: (url) => `Location: ${url}`,
    pickupRequestedTitle: "Pickup requested",
    pickupRequestedBody: (requester, time) => `${requester} requested a pickup at ${time}.`,
    pickupCancelledTitle: "Pickup request cancelled",
    pickupCancelledBody: (requester) => `${requester} cancelled the pickup request.`,
    note: (note) => `Note: ${note}`,
    leaveRequestedTitle: "Leave request",
    leaveRequested: (driver, type, period, days) =>
      `${driver} requested ${type} for ${period}` +
      (days === null ? "" : ` (${days} ${days === 1 ? "day" : "days"})`),
    seeDetails: (url) => `See the details in ${url}`,
    leaveCancelledTitle: "Leave cancelled",
    leaveCancelledByDriver: (driver, type, period) => `${driver} cancelled ${type} for ${period}.`,
    leaveCancelledForDriver: (by, type, period) => `Your ${type} for ${period} was cancelled by ${by}.`,
    reason: (reason) => `Reason: ${reason}`,
    restMarkedTitle: "Driver is resting today",
    restMarked: (driver, date) => `${driver} marked ${date} as a rest day.`,
    restCancelledTitle: "Rest day cancelled",
    restCancelled: (driver, date) => `${driver} cancelled the rest day for ${date}.`,
  },
  id: {
    pickupStarted: (driver, time) => `Chauffy: ${driver} sudah menjemput Anda pukul ${time}.`,
    driverArrived: (driver, time, place) =>
      place
        ? `Chauffy: ${driver} sudah tiba di titik jemput (${place}) - (${time}).`
        : `Chauffy: ${driver} sudah tiba di titik jemput (${time}).`,
    driverArrivedTitle: "Driver sudah tiba",
    driverArrivedBody: (driver, time, place) =>
      place
        ? `${driver} tiba di titik jemput (${place}) pukul ${time}.`
        : `${driver} tiba di titik jemput pukul ${time}.`,
    arrivalCancelled: (driver, time) => `Chauffy: ${driver} membatalkan status tiba di titik jemput (${time}).`,
    arrivalCancelledTitle: "Kedatangan driver dibatalkan",
    arrivalCancelledBody: (driver, time) => `${driver} membatalkan status tiba di titik jemput pukul ${time}.`,
    location: (url) => `Lokasi: ${url}`,
    pickupRequestedTitle: "Ada permintaan jemput",
    pickupRequestedBody: (requester, time) => `${requester} minta dijemput pukul ${time}.`,
    pickupCancelledTitle: "Permintaan jemput dibatalkan",
    pickupCancelledBody: (requester) => `${requester} membatalkan permintaan jemput.`,
    note: (note) => `Catatan: ${note}`,
    leaveRequestedTitle: "Pengajuan cuti",
    leaveRequested: (driver, type, period, days) =>
      `${driver} mengajukan ${type} untuk ${period}` + (days === null ? "" : ` (${days} hari)`),
    seeDetails: (url) => `Lihat detailnya di ${url}`,
    leaveCancelledTitle: "Cuti dibatalkan",
    leaveCancelledByDriver: (driver, type, period) => `${driver} membatalkan ${type} untuk ${period}.`,
    leaveCancelledForDriver: (by, type, period) => `${type} Anda untuk ${period} dibatalkan oleh ${by}.`,
    reason: (reason) => `Alasan: ${reason}`,
    restMarkedTitle: "Driver istirahat hari ini",
    restMarked: (driver, date) => `${driver} menandai ${date} sebagai hari istirahat.`,
    restCancelledTitle: "Hari istirahat dibatalkan",
    restCancelled: (driver, date) => `${driver} membatalkan hari istirahat ${date}.`,
  },
  it: {
    pickupStarted: (driver, time) => `Chauffy: ${driver} ti ha preso alle ${time}.`,
    driverArrived: (driver, time, place) =>
      place
        ? `Chauffy: ${driver} è arrivato al punto di ritiro (${place}) - (${time}).`
        : `Chauffy: ${driver} è arrivato al punto di ritiro (${time}).`,
    driverArrivedTitle: "L'autista è arrivato",
    driverArrivedBody: (driver, time, place) =>
      place
        ? `${driver} è arrivato al punto di ritiro (${place}) alle ${time}.`
        : `${driver} è arrivato al punto di ritiro alle ${time}.`,
    arrivalCancelled: (driver, time) => `Chauffy: ${driver} ha annullato l'arrivo al punto di ritiro (${time}).`,
    arrivalCancelledTitle: "Arrivo dell'autista annullato",
    arrivalCancelledBody: (driver, time) => `${driver} ha annullato l'arrivo al punto di ritiro alle ${time}.`,
    location: (url) => `Posizione: ${url}`,
    pickupRequestedTitle: "Ritiro richiesto",
    pickupRequestedBody: (requester, time) => `${requester} ha richiesto un ritiro alle ${time}.`,
    pickupCancelledTitle: "Richiesta di ritiro annullata",
    pickupCancelledBody: (requester) => `${requester} ha annullato la richiesta di ritiro.`,
    note: (note) => `Nota: ${note}`,
    leaveRequestedTitle: "Richiesta di assenza",
    leaveRequested: (driver, type, period, days) =>
      `${driver} ha richiesto ${type} per ${period}` +
      (days === null ? "" : ` (${days} ${days === 1 ? "giorno" : "giorni"})`),
    seeDetails: (url) => `Vedi i dettagli su ${url}`,
    leaveCancelledTitle: "Assenza annullata",
    leaveCancelledByDriver: (driver, type, period) => `${driver} ha annullato ${type} per ${period}.`,
    leaveCancelledForDriver: (by, type, period) => `${type} per ${period} è stata annullata da ${by}.`,
    reason: (reason) => `Motivo: ${reason}`,
    restMarkedTitle: "L'autista è a riposo oggi",
    restMarked: (driver, date) => `${driver} ha segnato ${date} come giorno di riposo.`,
    restCancelledTitle: "Giorno di riposo annullato",
    restCancelled: (driver, date) => `${driver} ha annullato il giorno di riposo del ${date}.`,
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

export function formatDate(isoDate: string, language: string): string {
  const [year, month, day] = isoDate.split("-").map(Number);
  return new Intl.DateTimeFormat(language, {
    day: "numeric",
    month: "short",
    year: "numeric",
    timeZone: "UTC",
  }).format(new Date(Date.UTC(year, month - 1, day)));
}

export function formatPeriod(start: string, end: string, language: string): string {
  const from = formatDate(start, language);
  return !end || end === start ? from : `${from} - ${formatDate(end, language)}`;
}

export function placeLabel(name: unknown, lat: unknown, lng: unknown): string | undefined {
  if (typeof name === "string" && name.trim() !== "") {
    return name.trim();
  }
  if (typeof lat === "number" && typeof lng === "number") {
    return `${lat.toFixed(5)}, ${lng.toFixed(5)}`;
  }
  return undefined;
}

export function mapUrl(lat: number, lng: number): string {
  return `https://www.openstreetmap.org/?mlat=${lat}&mlon=${lng}#map=17/${lat}/${lng}`;
}
