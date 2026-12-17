import '../../core/utils/date_only.dart';

Map<String, String> _names(Map<String, dynamic> json, String prefix) => {
  for (final code in const ['en', 'id', 'it'])
    code: (json['$prefix$code'] as String?)?.trim() ?? '',
};

String _pick(Map<String, String> names, String languageCode) {
  final picked = names[languageCode];
  if (picked != null && picked.isNotEmpty) {
    return picked;
  }
  return names['en'] ?? '';
}

class LeaveType {
  const LeaveType({
    required this.id,
    required this.code,
    required this.names,
    required this.earliestStartOffsetDays,
    this.reasonRequired = true,
    this.attachmentRequired = false,
  });

  factory LeaveType.fromJson(Map<String, dynamic> json) {
    return LeaveType(
      id: json['id'] as String,
      code: json['code'] as String,
      names: _names(json, 'name_'),
      earliestStartOffsetDays:
          (json['earliest_start_offset_days'] as num?)?.toInt() ?? 0,
      reasonRequired: json['reason_required'] as bool? ?? true,
      attachmentRequired: json['attachment_required'] as bool? ?? false,
    );
  }

  final String id;
  final String code;
  final Map<String, String> names;
  final int earliestStartOffsetDays;
  final bool reasonRequired;
  final bool attachmentRequired;

  String name(String languageCode) => _pick(names, languageCode);

  DateTime earliestStart(DateTime today) =>
      addDays(today, earliestStartOffsetDays);
}

enum LeaveStatus {
  active,
  cancelled;

  static LeaveStatus parse(String? value) =>
      value == 'cancelled' ? LeaveStatus.cancelled : LeaveStatus.active;
}

class LeaveRequest {
  const LeaveRequest({
    required this.id,
    required this.driverId,
    required this.typeCode,
    required this.typeNames,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.createdAt,
    this.reason,
    this.attachmentPath,
    this.attachmentName,
    this.attachmentMime,
    this.cancelledAt,
    this.cancelledById,
    this.cancelledByName,
    this.cancelReason,
    this.driverCanCancel = false,
  });

  factory LeaveRequest.fromJson(Map<String, dynamic> json) {
    final cancelledAt = json['cancelled_at'];
    return LeaveRequest(
      id: json['id'] as String,
      driverId: json['driver_id'] as String,
      typeCode: json['leave_type_code'] as String? ?? '',
      typeNames: _names(json, 'leave_type_name_'),
      startDate: parseDateOnly(json['start_date'] as String),
      endDate: parseDateOnly(json['end_date'] as String),
      reason: (json['reason'] as String?)?.trim(),
      attachmentPath: json['attachment_path'] as String?,
      attachmentName: json['attachment_name'] as String?,
      attachmentMime: json['attachment_mime'] as String?,
      status: LeaveStatus.parse(json['status'] as String?),
      createdAt: DateTime.parse(json['created_at'] as String),
      cancelledAt: cancelledAt is String ? DateTime.parse(cancelledAt) : null,
      cancelledById: json['cancelled_by'] as String?,
      cancelledByName: (json['cancelled_by_name'] as String?)?.trim(),
      cancelReason: json['cancel_reason'] as String?,
      driverCanCancel: json['driver_can_cancel'] as bool? ?? false,
    );
  }

  final String id;
  final String driverId;
  final String typeCode;
  final Map<String, String> typeNames;
  final DateTime startDate;
  final DateTime endDate;
  final String? reason;
  final String? attachmentPath;
  final String? attachmentName;
  final String? attachmentMime;
  final LeaveStatus status;
  final DateTime createdAt;
  final DateTime? cancelledAt;
  final String? cancelledById;
  final String? cancelledByName;
  final String? cancelReason;
  final bool driverCanCancel;

  bool get isActive => status == LeaveStatus.active;

  bool get hasAttachment => attachmentPath != null;

  bool get attachmentIsImage =>
      attachmentMime?.startsWith('image/') ??
      RegExp(
        r'\.(jpe?g|png)$',
        caseSensitive: false,
      ).hasMatch(attachmentName ?? '');

  bool get cancelledByDriver => cancelledById == driverId;

  int get dayCount => daysBetween(startDate, endDate) + 1;

  String typeName(String languageCode) => _pick(typeNames, languageCode);

  bool covers(DateTime date) =>
      !date.isBefore(startDate) && !date.isAfter(endDate);
}
