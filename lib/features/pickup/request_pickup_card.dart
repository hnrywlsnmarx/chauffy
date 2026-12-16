import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/errors/action_failure.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/time_format.dart';
import '../../core/utils/uuid.dart';
import '../../data/models/pickup_request.dart';
import '../../data/repositories/pickup_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_providers.dart';
import '../auth/session_state.dart';
import 'pickup_providers.dart';

const _noteMaxLength = 500;

class RequestPickupCard extends ConsumerStatefulWidget {
  const RequestPickupCard({super.key});

  @override
  ConsumerState<RequestPickupCard> createState() => _RequestPickupCardState();
}

class _RequestPickupCardState extends ConsumerState<RequestPickupCard> {
  bool _busy = false;
  String? _pendingRequestId;

  Future<void> _run(
    Future<PickupRequest> Function(PickupRepository repository) action,
    String Function(AppLocalizations l10n) successMessage,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await action(ref.read(pickupRepositoryProvider));
      ref.invalidate(pickupRequestsProvider);
      messenger.showSnackBar(SnackBar(content: Text(successMessage(l10n))));
    } catch (error) {
      final failure = classifyActionError(error);
      if (failure == ActionFailure.alreadyRequested ||
          failure == ActionFailure.requestClosed) {
        ref.invalidate(pickupRequestsProvider);
      }
      if (failure == ActionFailure.featureDisabled) {
        ref.invalidate(appFeaturesProvider);
      }
      messenger.showSnackBar(SnackBar(content: Text(failure.message(l10n))));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _request() async {
    final note = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.background,
      builder: (_) => const _RequestSheet(),
    );
    if (note == null || !mounted) {
      return;
    }
    final requestId = _pendingRequestId ??= generateUuidV4();
    await _run((repository) async {
      final created = await repository.request(
        requestId: requestId,
        note: note.trim().isEmpty ? null : note.trim(),
      );
      _pendingRequestId = null;
      return created;
    }, (l10n) => l10n.requestSent);
  }

  Future<void> _cancel(PickupRequest request) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.cancelRequestConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const ValueKey('confirm-cancel-request'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.confirmYes),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await _run(
        (repository) => repository.cancel(request.id),
        (l10n) => l10n.requestCancelled,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final session = ref.watch(sessionStateProvider);
    final userId = session is SessionReady ? session.profile.id : null;
    final requests = ref.watch(pickupRequestsProvider);
    if (requests is AsyncLoading && !requests.hasValue) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final open = (requests.value ?? const <PickupRequest>[])
        .where((r) => r.isOpen && r.requestedBy == userId)
        .firstOrNull;
    final arrivedAt = open?.isArrived == true ? open?.arrivedAt : null;
    final String key;
    final IconData icon;
    final String title;
    if (open == null) {
      key = 'request-idle';
      icon = Icons.hail;
      title = l10n.requestPickupTitle;
    } else if (arrivedAt != null) {
      key = 'request-arrived';
      icon = Icons.where_to_vote_outlined;
      title = l10n.driverArrivedTitle;
    } else {
      key = 'request-pending';
      icon = Icons.schedule;
      title = l10n.pickupRequestedTitle;
    }
    final muted = textTheme.bodyMedium?.copyWith(color: AppColors.muted);

    return Container(
      key: ValueKey(key),
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      decoration: BoxDecoration(
        color: open == null ? AppColors.field : AppColors.attention,
        borderRadius: const BorderRadius.all(Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.background,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 32, color: AppColors.primary),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          if (open == null)
            Text(
              l10n.requestPickupBody,
              textAlign: TextAlign.center,
              style: muted,
            )
          else ...[
            Text(
              arrivedAt != null
                  ? l10n.arrivedAt(formatClock(context, arrivedAt))
                  : l10n.requestedAt(formatClock(context, open.createdAt)),
              textAlign: TextAlign.center,
            ),
            if (open.note case final note?)
              Text(note, textAlign: TextAlign.center, style: muted),
            const SizedBox(height: 4),
            Text(
              arrivedAt != null
                  ? l10n.driverArrivedBody
                  : l10n.pickupPendingBody,
              textAlign: TextAlign.center,
              style: muted,
            ),
          ],
          const SizedBox(height: 28),
          if (open == null)
            FilledButton.icon(
              key: const ValueKey('request-pickup'),
              onPressed: _busy ? null : _request,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(60),
              ),
              icon: const Icon(Icons.hail),
              label: Text(l10n.requestPickupButton),
            )
          else
            OutlinedButton(
              key: const ValueKey('cancel-request'),
              onPressed: _busy ? null : () => _cancel(open),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
                shape: const StadiumBorder(),
              ),
              child: Text(l10n.cancelRequestButton),
            ),
        ],
      ),
    );
  }
}

class _RequestSheet extends StatefulWidget {
  const _RequestSheet();

  @override
  State<_RequestSheet> createState() => _RequestSheetState();
}

class _RequestSheetState extends State<_RequestSheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.requestPickupButton,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const ValueKey('request-note'),
            controller: _controller,
            maxLength: _noteMaxLength,
            minLines: 1,
            maxLines: 3,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(hintText: l10n.requestNoteHint),
          ),
          const SizedBox(height: 12),
          FilledButton(
            key: const ValueKey('send-request'),
            onPressed: () => Navigator.of(context).pop(_controller.text),
            child: Text(l10n.send),
          ),
        ],
      ),
    );
  }
}
