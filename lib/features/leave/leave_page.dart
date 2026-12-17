import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/profile_menu.dart';
import 'leave_request_form.dart';
import 'my_leave_list.dart';

class LeavePage extends StatefulWidget {
  const LeavePage({super.key, this.today});

  final DateTime? today;

  @override
  State<LeavePage> createState() => _LeavePageState();
}

class _LeavePageState extends State<LeavePage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.leaveTitle),
        actions: const [ProfileMenuButton()],
        bottom: TabBar(
          controller: _tabs,
          tabs: [
            Tab(
              key: const ValueKey('leave-tab-request'),
              text: l10n.leaveTabRequest,
            ),
            Tab(key: const ValueKey('leave-tab-mine'), text: l10n.leaveTabMine),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          LeaveRequestForm(
            today: widget.today,
            onSubmitted: () => _tabs.animateTo(1),
          ),
          const MyLeaveList(),
        ],
      ),
    );
  }
}
