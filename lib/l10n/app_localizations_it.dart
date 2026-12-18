// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Chauffy';

  @override
  String get signInTitle => 'Accedi';

  @override
  String get signInSubtitle => 'Accedi per continuare.';

  @override
  String get emailHint => 'Email';

  @override
  String get passwordHint => 'Password';

  @override
  String get showPassword => 'Mostra password';

  @override
  String get hidePassword => 'Nascondi password';

  @override
  String get signInButton => 'Accedi';

  @override
  String get forgotPasswordPrompt => 'Password dimenticata? ';

  @override
  String get contactAdmin => 'Contatta l\'amministratore.';

  @override
  String get emailRequired => 'L\'email è obbligatoria.';

  @override
  String get emailInvalid => 'Inserisci un indirizzo email valido.';

  @override
  String get passwordRequired => 'La password è obbligatoria.';

  @override
  String get authErrorNetwork =>
      'Impossibile raggiungere il server. Controlla la connessione internet e riprova.';

  @override
  String get authErrorInvalidCredentials => 'Email o password non corretti.';

  @override
  String get authErrorEmailNotConfirmed =>
      'Email non ancora confermata. Contatta l\'amministratore.';

  @override
  String get authErrorUserBanned =>
      'Questo account è bloccato. Contatta l\'amministratore.';

  @override
  String get authErrorRateLimited =>
      'Troppi tentativi. Attendi un momento e riprova.';

  @override
  String get authErrorUnknown => 'Si è verificato un errore. Riprova tra poco.';

  @override
  String get sessionLoadFailedTitle => 'Impossibile caricare l\'account';

  @override
  String get sessionLoadFailedBody =>
      'Controlla la connessione internet e riprova.';

  @override
  String get retry => 'Riprova';

  @override
  String get signOut => 'Esci';

  @override
  String get signOutFailed => 'Impossibile uscire. Riprova.';

  @override
  String get inactiveTitle => 'Account non attivo';

  @override
  String get inactiveBody =>
      'Il tuo account non è ancora stato attivato o non ha un ruolo assegnato. Contatta l\'amministratore per attivarlo.';

  @override
  String get checkAgain => 'Controlla di nuovo';

  @override
  String get shiftTitle => 'Turno';

  @override
  String get summaryTitle => 'Riepilogo';

  @override
  String greeting(String name) {
    return 'Ciao, $name';
  }

  @override
  String get languageLabel => 'Lingua';

  @override
  String get accountMenu => 'Account';

  @override
  String get roleDriver => 'Autista';

  @override
  String get roleDirector => 'Direttore';

  @override
  String get roleAdmin => 'Amministratore';

  @override
  String get tripReadyTitle => 'Pronto per il ritiro';

  @override
  String get tripReadyBody =>
      'Tocca Arrivato quando raggiungi il punto di ritiro.';

  @override
  String get arriveButton => 'Arrivato al punto di ritiro';

  @override
  String get arrivedTitle => 'Al punto di ritiro';

  @override
  String arrivedAt(String time) {
    return 'Arrivato alle $time';
  }

  @override
  String get arrivedBody => 'Tocca Inizio corsa quando il direttore è in auto.';

  @override
  String arrivalRecorded(String time) {
    return 'Arrivo registrato alle $time. Il direttore è stato avvisato.';
  }

  @override
  String get cancelArrivalButton => 'Annulla arrivo';

  @override
  String get cancelArrivalConfirm => 'Annullare questo arrivo?';

  @override
  String get arrivalCancelled => 'Arrivo annullato.';

  @override
  String get startTripButton => 'Inizio corsa';

  @override
  String get tripOpenTitle => 'In corsa';

  @override
  String tripStartedAt(String time) {
    return 'Iniziata alle $time';
  }

  @override
  String tripElapsed(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get dropOffButton => 'Fine corsa';

  @override
  String get dropOffConfirmTitle => 'Terminare la corsa?';

  @override
  String get dropOffConfirmBody => 'Assicurati che il direttore sia arrivato.';

  @override
  String get cancel => 'Annulla';

  @override
  String get confirmYes => 'Sì';

  @override
  String get gettingLocation => 'Rilevamento posizione…';

  @override
  String get saving => 'Salvataggio…';

  @override
  String tripStartRecorded(String time) {
    return 'Inizio corsa registrato alle $time.';
  }

  @override
  String dropOffRecorded(String time) {
    return 'Fine corsa registrata alle $time.';
  }

  @override
  String get recordedWithoutLocation => 'Posizione non disponibile.';

  @override
  String get pickupRequestedTitle => 'Ritiro richiesto';

  @override
  String requestedAt(String time) {
    return 'Richiesto alle $time';
  }

  @override
  String get requestPickupTitle => 'Hai bisogno di essere ritirato?';

  @override
  String get requestPickupBody => 'L\'autista verrà avvisato subito.';

  @override
  String get requestPickupButton => 'Richiedi ritiro';

  @override
  String get requestNoteHint => 'Nota (facoltativa), es. punto di ritiro';

  @override
  String get send => 'Invia';

  @override
  String get pickupPendingBody => 'In attesa dell\'autista.';

  @override
  String get driverArrivedTitle => 'L\'autista è arrivato';

  @override
  String get driverArrivedBody => 'L\'autista ti aspetta al punto di ritiro.';

  @override
  String get cancelRequestButton => 'Annulla richiesta';

  @override
  String get cancelRequestConfirm => 'Annullare questa richiesta di ritiro?';

  @override
  String get requestSent => 'Richiesta di ritiro inviata.';

  @override
  String get requestCancelled => 'Richiesta di ritiro annullata.';

  @override
  String get loadFailed => 'Impossibile caricare i dati.';

  @override
  String get summaryComingSoon => 'Il riepilogo giornaliero arriverà presto.';

  @override
  String get actionErrorNetwork =>
      'Impossibile raggiungere il server. Controlla la connessione internet e riprova.';

  @override
  String get actionErrorNotAllowed => 'Non hai l\'autorizzazione per farlo.';

  @override
  String get actionErrorOpenTripExists => 'C\'è già una corsa in corso.';

  @override
  String get actionErrorOverlap =>
      'Questo orario si sovrappone a un\'altra corsa.';

  @override
  String get actionErrorTripTooLong =>
      'Questa corsa è troppo lunga per essere chiusa. Chiedi all\'amministratore di correggerla.';

  @override
  String get actionErrorTripFlagged =>
      'Questa corsa è stata segnata come incompleta.';

  @override
  String get actionErrorAlreadyRequested =>
      'Hai già una richiesta di ritiro in attesa.';

  @override
  String get actionErrorRequestClosed =>
      'Questa richiesta non è più in attesa.';

  @override
  String get actionErrorArrivalClosed => 'Questo arrivo non è più attivo.';

  @override
  String get actionErrorNoteTooLong => 'Nota troppo lunga (max 500 caratteri).';

  @override
  String get actionErrorUnknown => 'Si è verificato un errore. Riprova.';

  @override
  String get navTripLog => 'Registro viaggi';

  @override
  String get navAttendance => 'Presenze';

  @override
  String get attendanceTitle => 'Presenze';

  @override
  String get clockInButton => 'Entrata';

  @override
  String get clockOutButton => 'Uscita';

  @override
  String get attendanceReadyTitle => 'Entrata non ancora registrata';

  @override
  String get attendanceReadyBody =>
      'Tocca il pulsante quando inizi a lavorare oggi.';

  @override
  String get attendanceOpenTitle => 'Entrata registrata';

  @override
  String get attendanceDoneTitle => 'Giornata conclusa';

  @override
  String get attendanceDoneLabel => 'Fatto';

  @override
  String clockedInAt(String time) {
    return 'Entrata alle $time';
  }

  @override
  String clockedOutAt(String time) {
    return 'Uscita alle $time';
  }

  @override
  String clockInRecorded(String time) {
    return 'Entrata registrata alle $time.';
  }

  @override
  String clockOutRecorded(String time) {
    return 'Uscita registrata alle $time.';
  }

  @override
  String get clockOutConfirmTitle => 'Registrare l\'uscita ora?';

  @override
  String get clockOutConfirmBody =>
      'L\'entrata si può registrare una sola volta al giorno.';

  @override
  String get clockInConfirmTitle => 'Registrare l\'entrata ora?';

  @override
  String get clockInConfirmBody =>
      'L\'orario di inizio verrà registrato adesso.';

  @override
  String get restButton => 'Riposo';

  @override
  String get cancelRestButton => 'Annulla riposo';

  @override
  String get restConfirmTitle => 'Oggi giorno di riposo?';

  @override
  String get restConfirmBody =>
      'Non potrai registrare l\'entrata oggi se non lo annulli. Il direttore verrà avvisato.';

  @override
  String get cancelRestConfirmTitle => 'Annullare il riposo di oggi?';

  @override
  String get cancelRestConfirmBody =>
      'Dopo l\'annullamento potrai registrare l\'entrata. Il direttore verrà avvisato.';

  @override
  String get restRecorded => 'Oggi è segnato come giorno di riposo.';

  @override
  String get restCancelled => 'Giorno di riposo annullato.';

  @override
  String get attendanceRestingTitle => 'Riposo oggi';

  @override
  String restedAt(String time) {
    return 'Segnato alle $time';
  }

  @override
  String get restOnlyWorkingDays =>
      'Il riposo è disponibile solo nei giorni lavorativi.';

  @override
  String get restOnLeaveToday => 'Oggi sei in assenza.';

  @override
  String get actionErrorRestedToday =>
      'Oggi è un giorno di riposo. Annullalo prima di registrare l\'entrata.';

  @override
  String get actionErrorRestNotWorkingDay =>
      'Il riposo si può segnare solo nei giorni lavorativi.';

  @override
  String get actionErrorRestOnLeave => 'Oggi sei in assenza.';

  @override
  String get actionErrorAlreadyRested =>
      'Oggi è già segnato come giorno di riposo.';

  @override
  String get actionErrorRestNotToday =>
      'Si può annullare solo il riposo di oggi.';

  @override
  String get actionErrorAlreadyClockedIn =>
      'Hai già registrato l\'entrata oggi.';

  @override
  String get actionErrorAttendanceDayEnded =>
      'Quella giornata è conclusa. Registra l\'entrata per oggi.';

  @override
  String get actionErrorFeatureDisabled =>
      'Questa funzione è disattivata. La schermata è stata aggiornata.';

  @override
  String get noFeaturesTitle => 'Nessuna funzione attiva';

  @override
  String get noFeaturesBody =>
      'Chiedi all\'amministratore di attivare una funzione. Trascina in basso per aggiornare.';

  @override
  String get navSummary => 'Riepilogo';

  @override
  String get navLeave => 'Assenze';

  @override
  String get attendanceSummaryTitle => 'Riepilogo presenze';

  @override
  String get summaryPreviousMonth => 'Mese precedente';

  @override
  String get summaryNextMonth => 'Mese successivo';

  @override
  String get summaryFilterAll => 'Tutti';

  @override
  String get summaryFilterComplete => 'Completi';

  @override
  String get summaryFilterIncomplete => 'Incompleti';

  @override
  String get summaryEmpty => 'Nessuna presenza o assenza in questo mese.';

  @override
  String get summaryEmptyFiltered => 'Nessun risultato per questo filtro.';

  @override
  String get summaryStateOpen => 'Ancora in servizio';

  @override
  String get summaryStateIncomplete => 'Uscita mancante';

  @override
  String summaryWorked(String duration) {
    return 'Lavoro $duration';
  }

  @override
  String summaryOvertime(String duration) {
    return 'Straordinario $duration';
  }

  @override
  String get summaryWeekend => 'Fine settimana';

  @override
  String summaryOnLeave(String type) {
    return 'In assenza: $type';
  }

  @override
  String get summaryOffline => 'Registrato offline';

  @override
  String get leaveTitle => 'Assenze';

  @override
  String get leaveTabRequest => 'Richiesta';

  @override
  String get leaveTabMine => 'Le mie assenze';

  @override
  String get leaveTypeLabel => 'Tipo di assenza';

  @override
  String get leaveTypeRequired => 'Scegli un tipo di assenza.';

  @override
  String get leaveStartLabel => 'Data di inizio';

  @override
  String get leaveEndLabel => 'Data di fine';

  @override
  String get leaveDateRequired => 'Scegli una data.';

  @override
  String leaveEarliestStart(String date) {
    return 'Può iniziare dal $date.';
  }

  @override
  String get leaveReasonLabel => 'Motivo';

  @override
  String get leaveReasonHint => 'Scrivi il motivo dell\'assenza';

  @override
  String get leaveReasonRequired => 'Scrivi un motivo.';

  @override
  String get leaveSubmit => 'Invia richiesta';

  @override
  String get leaveSubmitted => 'Richiesta inviata.';

  @override
  String leaveDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get leaveNoTypes =>
      'Nessun tipo di assenza disponibile. Contatta l\'amministratore.';

  @override
  String get myLeaveEmpty => 'Non hai ancora richieste di assenza.';

  @override
  String get leaveStatusActive => 'Attiva';

  @override
  String get leaveStatusCancelled => 'Annullata';

  @override
  String leaveCancelledBy(String name) {
    return 'Annullata da $name';
  }

  @override
  String get leaveCancelledByYou => 'Annullata da te';

  @override
  String leaveReasonLine(String reason) {
    return 'Motivo: $reason';
  }

  @override
  String get leaveCancelButton => 'Annulla assenza';

  @override
  String get leaveCancelTitle => 'Annullare questa assenza?';

  @override
  String get leaveCancelBody => 'Il direttore riceverà una notifica.';

  @override
  String get leaveCancelReasonLabel => 'Motivo (facoltativo)';

  @override
  String get leaveKeep => 'Mantieni';

  @override
  String get leaveCancelDone => 'Assenza annullata.';

  @override
  String get leaveCancelLocked =>
      'L\'assenza è già iniziata e non può più essere annullata qui.';

  @override
  String get actionErrorReasonRequired => 'Scrivi un motivo.';

  @override
  String get actionErrorReasonTooLong =>
      'Il motivo è troppo lungo (max 500 caratteri).';

  @override
  String get actionErrorLeaveEndBeforeStart =>
      'La data di fine non può precedere quella di inizio.';

  @override
  String get actionErrorLeaveTooLong =>
      'Una richiesta può coprire al massimo 60 giorni.';

  @override
  String get actionErrorLeaveNoWorkingDays =>
      'Le date selezionate non contengono giorni lavorativi.';

  @override
  String get actionErrorLeaveStartTooEarly =>
      'Questo tipo di assenza non può iniziare in quella data.';

  @override
  String get actionErrorLeaveTooFarAhead =>
      'L\'assenza si può richiedere al massimo con un anno di anticipo.';

  @override
  String get actionErrorLeaveTypeUnavailable =>
      'Questo tipo di assenza non è più disponibile.';

  @override
  String get actionErrorLeaveOverlap => 'Hai già un\'assenza in quelle date.';

  @override
  String get actionErrorLeaveAlreadyStarted =>
      'Questa assenza è già iniziata e non può più essere annullata.';

  @override
  String get summaryBreakdownTitle => 'Riepilogo';

  @override
  String get summaryBreakdownShow => 'Mostra';

  @override
  String get summaryBreakdownHide => 'Nascondi';

  @override
  String get summaryGroupAttendance => 'Presenze';

  @override
  String get summaryGroupHours => 'Ore di lavoro';

  @override
  String get summaryGroupOvertime => 'Straordinario';

  @override
  String get summaryGroupOverall => 'Complessivo';

  @override
  String get summaryGroupLeaveResting => 'Ferie e riposo';

  @override
  String get summaryBucketRegular => 'Giorno feriale';

  @override
  String get summaryBucketSaturday => 'Sabato';

  @override
  String get summaryBucketSundayHoliday => 'Domenica / festivi';

  @override
  String get summaryOvertimeRegularSaturday =>
      'Straordinario (feriale + sabato)';

  @override
  String get summaryOvertimeTotal => 'Straordinario totale';

  @override
  String get summaryWorkedWithOvertime => 'Ore di lavoro + straordinario';

  @override
  String get summaryLeave => 'Ferie';

  @override
  String get summaryLeaveNote => 'Giorni di ferie attive questo mese';

  @override
  String get summaryResting => 'Riposo';

  @override
  String get summaryRestingNote =>
      'Giorni di riposo segnati, più i giorni lavorativi senza presenza né ferie fino a ieri';

  @override
  String get close => 'Chiudi';

  @override
  String get leaveAttachmentLabel => 'Allegato';

  @override
  String get leaveAttachmentRequiredHint =>
      'Obbligatorio per questo tipo di assenza, ad es. un certificato medico. JPG, PNG o PDF, max 2 MB.';

  @override
  String get leaveAttachmentCamera => 'Scatta foto';

  @override
  String get leaveAttachmentFile => 'Scegli file';

  @override
  String get leaveAttachmentRemove => 'Rimuovi allegato';

  @override
  String get leaveAttachmentRequired => 'Aggiungi un allegato.';

  @override
  String get leaveAttachmentTooLarge => 'Il file supera i 2 MB.';

  @override
  String get leaveAttachmentUnsupported =>
      'Sono ammessi solo file JPG, PNG o PDF.';

  @override
  String get leaveAttachmentPickFailed =>
      'Impossibile aprire la fotocamera o i file. Controlla i permessi dell\'app.';

  @override
  String get leaveAttachmentOpenFailed => 'Impossibile aprire l\'allegato.';

  @override
  String get actionErrorAttachmentUpload =>
      'Caricamento dell\'allegato non riuscito. Riprova.';
}
