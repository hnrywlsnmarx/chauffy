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
  String get clockInConfirmTitle => 'Clock in sekarang?';

  @override
  String get clockInConfirmBody => 'Jam mulai kerja akan dicatat sekarang.';

  @override
  String get restButton => 'Istirahat';

  @override
  String get cancelRestButton => 'Batalkan istirahat';

  @override
  String get restConfirmTitle => 'Istirahat hari ini?';

  @override
  String get restConfirmBody =>
      'Anda tidak bisa clock in hari ini kecuali dibatalkan. Direktur akan diberi tahu.';

  @override
  String get cancelRestConfirmTitle => 'Batalkan istirahat hari ini?';

  @override
  String get cancelRestConfirmBody =>
      'Setelah dibatalkan Anda bisa clock in. Direktur akan diberi tahu.';

  @override
  String get restRecorded => 'Hari ini ditandai sebagai hari istirahat.';

  @override
  String get restCancelled => 'Hari istirahat dibatalkan.';

  @override
  String get attendanceRestingTitle => 'Istirahat hari ini';

  @override
  String restedAt(String time) {
    return 'Ditandai pukul $time';
  }

  @override
  String get restOnlyWorkingDays => 'Istirahat hanya tersedia di hari kerja.';

  @override
  String get restOnLeaveToday => 'Anda sedang cuti hari ini.';

  @override
  String get actionErrorRestedToday =>
      'Hari ini ditandai istirahat. Batalkan dulu untuk clock in.';

  @override
  String get actionErrorRestNotWorkingDay =>
      'Istirahat hanya bisa ditandai di hari kerja.';

  @override
  String get actionErrorRestOnLeave => 'Anda sedang cuti hari ini.';

  @override
  String get actionErrorAlreadyRested => 'Hari ini sudah ditandai istirahat.';

  @override
  String get actionErrorRestNotToday =>
      'Hanya istirahat hari ini yang bisa dibatalkan.';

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
      'Minta admin menyalakan salah satu fitur. Tarik ke bawah untuk memuat ulang.';

  @override
  String get navSummary => 'Rekap';

  @override
  String get navLeave => 'Cuti';

  @override
  String get attendanceSummaryTitle => 'Rekap Absensi';

  @override
  String get summaryPreviousMonth => 'Bulan sebelumnya';

  @override
  String get summaryNextMonth => 'Bulan berikutnya';

  @override
  String get summaryFilterAll => 'Semua';

  @override
  String get summaryFilterComplete => 'Lengkap';

  @override
  String get summaryFilterIncomplete => 'Belum lengkap';

  @override
  String get summaryEmpty => 'Tidak ada absensi atau cuti di bulan ini.';

  @override
  String get summaryEmptyFiltered => 'Tidak ada data untuk filter ini.';

  @override
  String get summaryStateOpen => 'Belum clock out';

  @override
  String get summaryStateIncomplete => 'Tidak clock out';

  @override
  String summaryWorked(String duration) {
    return 'Kerja $duration';
  }

  @override
  String summaryOvertime(String duration) {
    return 'Lembur $duration';
  }

  @override
  String get summaryWeekend => 'Akhir pekan';

  @override
  String summaryOnLeave(String type) {
    return 'Cuti: $type';
  }

  @override
  String get summaryOffline => 'Tercatat offline';

  @override
  String get leaveTitle => 'Cuti';

  @override
  String get leaveTabRequest => 'Ajukan Cuti';

  @override
  String get leaveTabMine => 'Cuti Saya';

  @override
  String get leaveTypeLabel => 'Jenis cuti';

  @override
  String get leaveTypeRequired => 'Pilih jenis cuti.';

  @override
  String get leaveStartLabel => 'Tanggal mulai';

  @override
  String get leaveEndLabel => 'Tanggal selesai';

  @override
  String get leaveDateRequired => 'Pilih tanggal.';

  @override
  String leaveEarliestStart(String date) {
    return 'Bisa mulai dari $date.';
  }

  @override
  String get leaveReasonLabel => 'Alasan';

  @override
  String get leaveReasonHint => 'Tulis alasan cuti Anda';

  @override
  String get leaveReasonRequired => 'Tulis alasannya.';

  @override
  String get leaveSubmit => 'Ajukan cuti';

  @override
  String get leaveSubmitted => 'Pengajuan cuti terkirim.';

  @override
  String leaveDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari',
    );
    return '$_temp0';
  }

  @override
  String get leaveNoTypes => 'Belum ada jenis cuti. Hubungi admin.';

  @override
  String get myLeaveEmpty => 'Belum ada pengajuan cuti.';

  @override
  String get leaveStatusActive => 'Aktif';

  @override
  String get leaveStatusCancelled => 'Dibatalkan';

  @override
  String leaveCancelledBy(String name) {
    return 'Dibatalkan oleh $name';
  }

  @override
  String get leaveCancelledByYou => 'Dibatalkan oleh Anda';

  @override
  String leaveReasonLine(String reason) {
    return 'Alasan: $reason';
  }

  @override
  String get leaveCancelButton => 'Batalkan cuti';

  @override
  String get leaveCancelTitle => 'Batalkan cuti ini?';

  @override
  String get leaveCancelBody => 'Direktur akan diberi tahu.';

  @override
  String get leaveCancelReasonLabel => 'Alasan (opsional)';

  @override
  String get leaveKeep => 'Tidak jadi';

  @override
  String get leaveCancelDone => 'Cuti dibatalkan.';

  @override
  String get leaveCancelLocked =>
      'Cuti sudah dimulai, jadi tidak bisa dibatalkan dari sini.';

  @override
  String get actionErrorReasonRequired => 'Tulis alasannya.';

  @override
  String get actionErrorReasonTooLong =>
      'Alasan terlalu panjang (maks. 500 karakter).';

  @override
  String get actionErrorLeaveEndBeforeStart =>
      'Tanggal selesai tidak boleh sebelum tanggal mulai.';

  @override
  String get actionErrorLeaveTooLong => 'Satu pengajuan maksimal 60 hari.';

  @override
  String get actionErrorLeaveNoWorkingDays =>
      'Tanggal yang dipilih tidak berisi hari kerja.';

  @override
  String get actionErrorLeaveStartTooEarly =>
      'Jenis cuti ini tidak bisa dimulai di tanggal itu.';

  @override
  String get actionErrorLeaveTooFarAhead =>
      'Cuti hanya bisa diajukan maksimal 1 tahun ke depan.';

  @override
  String get actionErrorLeaveTypeUnavailable =>
      'Jenis cuti ini sudah tidak tersedia.';

  @override
  String get actionErrorLeaveOverlap =>
      'Anda sudah punya cuti di tanggal tersebut.';

  @override
  String get actionErrorLeaveAlreadyStarted =>
      'Cuti ini sudah dimulai dan tidak bisa dibatalkan lagi.';

  @override
  String get summaryBreakdownTitle => 'Ringkasan';

  @override
  String get summaryBreakdownShow => 'Tampilkan';

  @override
  String get summaryBreakdownHide => 'Sembunyikan';

  @override
  String get summaryGroupAttendance => 'Absensi';

  @override
  String get summaryGroupHours => 'Jam kerja';

  @override
  String get summaryGroupOvertime => 'Overtime';

  @override
  String get summaryGroupOverall => 'Keseluruhan';

  @override
  String get summaryGroupLeaveResting => 'Cuti & istirahat';

  @override
  String get summaryBucketRegular => 'Hari biasa';

  @override
  String get summaryBucketSaturday => 'Sabtu';

  @override
  String get summaryBucketSundayHoliday => 'Minggu / libur nasional';

  @override
  String get summaryOvertimeRegularSaturday => 'Overtime (hari biasa + Sabtu)';

  @override
  String get summaryOvertimeTotal => 'Total overtime';

  @override
  String get summaryWorkedWithOvertime => 'Jam kerja + overtime';

  @override
  String get summaryLeave => 'Cuti';

  @override
  String get summaryLeaveNote => 'Hari cuti aktif di bulan ini';

  @override
  String get summaryResting => 'Istirahat';

  @override
  String get summaryRestingNote =>
      'Hari istirahat yang ditandai, ditambah hari kerja tanpa absen dan tanpa cuti sampai kemarin';

  @override
  String get close => 'Tutup';

  @override
  String get leaveAttachmentLabel => 'Lampiran';

  @override
  String get leaveAttachmentRequiredHint =>
      'Wajib untuk jenis cuti ini, misalnya surat dokter. JPG, PNG, atau PDF, maks. 2 MB.';

  @override
  String get leaveAttachmentCamera => 'Ambil foto';

  @override
  String get leaveAttachmentFile => 'Pilih file';

  @override
  String get leaveAttachmentRemove => 'Hapus lampiran';

  @override
  String get leaveAttachmentRequired => 'Tambahkan lampiran.';

  @override
  String get leaveAttachmentTooLarge => 'Ukuran file lebih dari 2 MB.';

  @override
  String get leaveAttachmentUnsupported => 'Hanya file JPG, PNG, atau PDF.';

  @override
  String get leaveAttachmentPickFailed =>
      'Tidak bisa membuka kamera atau file. Periksa izin aplikasi.';

  @override
  String get leaveAttachmentOpenFailed => 'Lampiran tidak bisa dibuka.';

  @override
  String get actionErrorAttachmentUpload =>
      'Lampiran gagal diunggah. Coba lagi.';
}
