import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/utils/date_only.dart';
import '../models/leave.dart';
import '../models/leave_attachment.dart';
import '../supabase_client_provider.dart';

const _leaveColumns =
    'id, driver_id, leave_type_code, leave_type_name_en, leave_type_name_id, '
    'leave_type_name_it, start_date, end_date, reason, status, created_at, '
    'cancelled_at, cancelled_by, cancelled_by_name, cancel_reason, '
    'driver_can_cancel, attachment_path, attachment_name, attachment_mime';

const leaveAttachmentBucket = 'leave-attachments';

class LeaveRepository {
  LeaveRepository(this._client);

  final SupabaseClient _client;

  Future<List<LeaveType>> fetchTypes() async {
    final rows = await _client
        .from('leave_types')
        .select(
          'id, code, name_en, name_id, name_it, earliest_start_offset_days, '
          'reason_required, attachment_required',
        )
        .eq('is_active', true)
        .order('sort_order')
        .order('code');
    return [for (final row in rows) LeaveType.fromJson(row)];
  }

  Future<List<LeaveRequest>> fetchMine(String driverId) async {
    final rows = await _client
        .from('leave_log')
        .select(_leaveColumns)
        .eq('driver_id', driverId)
        .order('start_date', ascending: false)
        .order('created_at', ascending: false)
        .limit(200);
    return [for (final row in rows) LeaveRequest.fromJson(row)];
  }

  Future<List<LeaveRequest>> fetchActiveBetween(
    String driverId,
    DateTime from,
    DateTime to,
  ) async {
    final rows = await _client
        .from('leave_log')
        .select(_leaveColumns)
        .eq('driver_id', driverId)
        .eq('status', 'active')
        .lte('start_date', formatIsoDate(to))
        .gte('end_date', formatIsoDate(from));
    return [for (final row in rows) LeaveRequest.fromJson(row)];
  }

  Future<void> requestLeave({
    required String requestId,
    required String leaveTypeId,
    required DateTime startDate,
    required DateTime endDate,
    String? reason,
    LeaveAttachment? attachment,
  }) async {
    String? path;
    if (attachment != null) {
      path = await _upload(requestId, attachment);
    }
    await _client.rpc<dynamic>(
      'request_leave',
      params: {
        'p_request_id': requestId,
        'p_leave_type_id': leaveTypeId,
        'p_start_date': formatIsoDate(startDate),
        'p_end_date': formatIsoDate(endDate),
        'p_reason': reason,
        'p_attachment_path': path,
      },
    );
  }

  Future<String> _upload(String requestId, LeaveAttachment attachment) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const AuthException('not_signed_in');
    }
    final path = '$userId/$requestId/${safeAttachmentName(attachment.name)}';
    try {
      await _client.storage
          .from(leaveAttachmentBucket)
          .uploadBinary(
            path,
            attachment.bytes,
            fileOptions: FileOptions(
              contentType: attachment.mimeType,
              upsert: false,
            ),
          );
    } on StorageException catch (error) {
      if (!_isDuplicate(error)) {
        rethrow;
      }
    }
    return path;
  }

  bool _isDuplicate(StorageException error) =>
      error.statusCode == '409' ||
      (error.error ?? '').toLowerCase().contains('duplicate') ||
      error.message.toLowerCase().contains('already exists');

  Future<String> attachmentUrl(String path) {
    return _client.storage
        .from(leaveAttachmentBucket)
        .createSignedUrl(path, 300);
  }

  Future<void> cancel(String requestId, {String? reason}) async {
    await _client.rpc<dynamic>(
      'cancel_leave_request',
      params: {'p_request_id': requestId, 'p_reason': reason},
    );
  }
}

final leaveRepositoryProvider = Provider<LeaveRepository>((ref) {
  return LeaveRepository(ref.watch(supabaseClientProvider));
});
