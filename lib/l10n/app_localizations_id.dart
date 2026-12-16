// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Chauffy';

  @override
  String get signInTitle => 'Masuk';

  @override
  String get signInSubtitle => 'Silakan masuk untuk melanjutkan.';

  @override
  String get emailHint => 'Email';

  @override
  String get passwordHint => 'Kata sandi';

  @override
  String get showPassword => 'Tampilkan kata sandi';

  @override
  String get hidePassword => 'Sembunyikan kata sandi';

  @override
  String get signInButton => 'Masuk';

  @override
  String get forgotPasswordPrompt => 'Lupa kata sandi? ';

  @override
  String get contactAdmin => 'Hubungi admin.';

  @override
  String get emailRequired => 'Email wajib diisi.';

  @override
  String get emailInvalid => 'Format email tidak valid.';

  @override
  String get passwordRequired => 'Kata sandi wajib diisi.';

  @override
  String get authErrorNetwork =>
      'Tidak dapat terhubung ke server. Periksa koneksi internet lalu coba lagi.';

  @override
  String get authErrorInvalidCredentials => 'Email atau kata sandi salah.';

  @override
  String get authErrorEmailNotConfirmed =>
      'Email belum dikonfirmasi. Hubungi admin.';

  @override
  String get authErrorUserBanned => 'Akun diblokir. Hubungi admin.';

  @override
  String get authErrorRateLimited =>
      'Terlalu banyak percobaan. Tunggu sebentar lalu coba lagi.';

  @override
  String get authErrorUnknown =>
      'Terjadi kesalahan. Coba lagi beberapa saat lagi.';

  @override
  String get sessionLoadFailedTitle => 'Gagal memuat data akun';

  @override
  String get sessionLoadFailedBody =>
      'Periksa koneksi internet lalu coba lagi.';

  @override
  String get retry => 'Coba lagi';

  @override
  String get signOut => 'Keluar';

  @override
  String get signOutFailed => 'Gagal keluar. Coba lagi.';

  @override
  String get inactiveTitle => 'Akun belum aktif';

  @override
  String get inactiveBody =>
      'Akun Anda belum diaktifkan atau belum memiliki peran. Hubungi admin untuk mengaktifkan akun.';

  @override
  String get checkAgain => 'Periksa lagi';

  @override
  String get shiftTitle => 'Shift';

  @override
  String get summaryTitle => 'Ringkasan';

  @override
  String greeting(String name) {
    return 'Halo, $name';
  }

  @override
  String get languageLabel => 'Bahasa';

  @override
  String get accountMenu => 'Akun';

  @override
  String get roleDriver => 'Driver';

  @override
  String get roleDirector => 'Direktur';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get tripReadyTitle => 'Siap menjemput';

  @override
  String get tripReadyBody => 'Tekan Sudah tiba saat sampai di titik jemput.';

  @override
  String get arriveButton => 'Sudah tiba di titik jemput';

  @override
  String get arrivedTitle => 'Di titik jemput';

  @override
  String arrivedAt(String time) {
    return 'Tiba pukul $time';
  }

  @override
  String get arrivedBody => 'Tekan Mulai perjalanan setelah direktur naik.';

  @override
  String arrivalRecorded(String time) {
    return 'Tiba tercatat pukul $time. Direktur sudah diberi tahu.';
  }

  @override
  String get cancelArrivalButton => 'Batalkan status tiba';

  @override
  String get cancelArrivalConfirm => 'Batalkan status tiba ini?';

  @override
  String get arrivalCancelled => 'Status tiba dibatalkan.';

  @override
  String get startTripButton => 'Mulai perjalanan';

  @override
  String get tripOpenTitle => 'Sedang mengantar';

  @override
  String tripStartedAt(String time) {
    return 'Berangkat pukul $time';
  }

  @override
  String tripElapsed(int hours, int minutes) {
    return '$hours j $minutes m';
  }

  @override
  String get dropOffButton => 'Selesai Antar';

  @override
  String get dropOffConfirmTitle => 'Selesaikan perjalanan ini?';

  @override
  String get dropOffConfirmBody => 'Pastikan direktur sudah sampai tujuan.';

  @override
  String get cancel => 'Batal';

  @override
  String get confirmYes => 'Ya';

  @override
  String get gettingLocation => 'Mengambil lokasi…';

  @override
  String get saving => 'Menyimpan…';

  @override
  String tripStartRecorded(String time) {
    return 'Perjalanan dimulai pukul $time.';
  }

  @override
  String dropOffRecorded(String time) {
    return 'Selesai antar tercatat pukul $time.';
  }

  @override
  String get recordedWithoutLocation => 'Lokasi tidak tersedia.';

  @override
  String get pickupRequestedTitle => 'Ada permintaan jemput';

  @override
  String requestedAt(String time) {
    return 'Diminta pukul $time';
  }

  @override
  String get requestPickupTitle => 'Perlu dijemput?';

  @override
  String get requestPickupBody => 'Driver akan langsung diberi tahu.';

  @override
  String get requestPickupButton => 'Minta jemput';

  @override
  String get requestNoteHint => 'Catatan (opsional), mis. titik jemput';

  @override
  String get send => 'Kirim';

  @override
  String get pickupPendingBody => 'Menunggu driver.';

  @override
  String get driverArrivedTitle => 'Driver sudah tiba';

  @override
  String get driverArrivedBody => 'Driver menunggu di titik jemput.';

  @override
  String get cancelRequestButton => 'Batalkan permintaan';

  @override
  String get cancelRequestConfirm => 'Batalkan permintaan jemput ini?';

  @override
  String get requestSent => 'Permintaan jemput terkirim.';

  @override
  String get requestCancelled => 'Permintaan jemput dibatalkan.';

  @override
  String get loadFailed => 'Gagal memuat data.';

  @override
  String get summaryComingSoon => 'Ringkasan harian segera hadir.';

  @override
  String get actionErrorNetwork =>
      'Tidak dapat terhubung ke server. Periksa koneksi internet lalu coba lagi.';

  @override
  String get actionErrorNotAllowed => 'Anda tidak memiliki akses untuk ini.';

  @override
  String get actionErrorOpenTripExists => 'Masih ada perjalanan yang berjalan.';

  @override
  String get actionErrorOverlap =>
      'Waktu ini bertabrakan dengan perjalanan lain.';

  @override
  String get actionErrorTripTooLong =>
      'Perjalanan ini terlalu lama untuk ditutup. Minta admin mengoreksinya.';

  @override
  String get actionErrorTripFlagged =>
      'Perjalanan ini sudah ditandai tidak lengkap.';

  @override
  String get actionErrorAlreadyRequested =>
      'Anda masih punya permintaan jemput yang menunggu.';

  @override
  String get actionErrorRequestClosed => 'Permintaan ini sudah tidak menunggu.';

  @override
  String get actionErrorArrivalClosed => 'Status tiba ini sudah tidak aktif.';

  @override
  String get actionErrorNoteTooLong =>
      'Catatan terlalu panjang (maks. 500 karakter).';

  @override
  String get actionErrorUnknown => 'Terjadi kesalahan. Coba lagi.';

  @override
  String get navTripLog => 'Log Perjalanan';

  @override
  String get navAttendance => 'Absensi';

  @override
  String get attendanceTitle => 'Absensi';

  @override
  String get clockInButton => 'Clock In';

  @override
  String get clockOutButton => 'Clock Out';

  @override
  String get attendanceReadyTitle => 'Belum clock in';

  @override
  String get attendanceReadyBody => 'Tekan tombol saat mulai kerja hari ini.';

  @override
  String get attendanceOpenTitle => 'Sudah clock in';

  @override
  String get attendanceDoneTitle => 'Selesai hari ini';

  @override
  String get attendanceDoneLabel => 'Selesai';

  @override
  String clockedInAt(String time) {
    return 'Clock in pukul $time';
  }

  @override
  String clockedOutAt(String time) {
    return 'Clock out pukul $time';
  }

  @override
  String clockInRecorded(String time) {
    return 'Clock in tercatat pukul $time.';
  }

  @override
  String clockOutRecorded(String time) {
    return 'Clock out tercatat pukul $time.';
  }

  @override
  String get clockOutConfirmTitle => 'Clock out sekarang?';

  @override
  String get clockOutConfirmBody => 'Clock in hanya bisa sekali sehari.';

  @override
  String get actionErrorAlreadyClockedIn => 'Anda sudah clock in hari ini.';

  @override
  String get actionErrorAttendanceDayEnded =>
      'Hari absensi itu sudah lewat. Silakan clock in untuk hari ini.';

  @override
  String get actionErrorFeatureDisabled =>
      'Fitur ini sedang dimatikan. Tampilan sudah diperbarui.';

  @override
  String get noFeaturesTitle => 'Belum ada fitur yang aktif';

  @override
  String get noFeaturesBody =>
      'Minta admin menyalakan Absensi atau Log Perjalanan. Tarik ke bawah untuk memuat ulang.';
}
