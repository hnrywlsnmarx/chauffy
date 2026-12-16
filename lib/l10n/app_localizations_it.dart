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
      'Chiedi all\'amministratore di attivare Presenze o Registro viaggi. Trascina in basso per aggiornare.';
}
