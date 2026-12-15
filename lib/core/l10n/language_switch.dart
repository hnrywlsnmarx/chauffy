import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import 'locale_controller.dart';

const _flagRegions = {'en': 'GB', 'id': 'ID', 'it': 'IT'};

String? languageFlag(String languageCode) {
  final region = _flagRegions[languageCode];
  if (region == null) {
    return null;
  }
  return String.fromCharCodes(
    region.codeUnits.map((unit) => 0x1F1E6 + unit - 0x41),
  );
}

class LanguageSwitch extends ConsumerWidget {
  const LanguageSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(localeControllerProvider);
    return Semantics(
      label: AppLocalizations.of(context).languageLabel,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: const BoxDecoration(
          color: AppColors.field,
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final locale in AppLocalizations.supportedLocales)
              _LanguageChip(
                locale: locale,
                selected: locale == current,
                onTap: () =>
                    ref.read(localeControllerProvider.notifier).select(locale),
              ),
          ],
        ),
      ),
    );
  }
}

class _FlagCode extends StatelessWidget {
  const _FlagCode({required this.locale, this.color = AppColors.muted});

  final Locale locale;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final flag = languageFlag(locale.languageCode);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (flag != null) ...[
          ExcludeSemantics(
            child: Text(flag, style: const TextStyle(fontSize: 15)),
          ),
          const SizedBox(width: 6),
        ],
        Text(
          locale.languageCode.toUpperCase(),
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _LanguageChip extends StatelessWidget {
  const _LanguageChip({
    required this.locale,
    required this.selected,
    required this.onTap,
  });

  final Locale locale;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        key: ValueKey('language-${locale.languageCode}'),
        onTap: selected ? null : onTap,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: const BorderRadius.all(Radius.circular(16)),
          ),
          child: _FlagCode(
            locale: locale,
            color: selected ? AppColors.background : AppColors.muted,
          ),
        ),
      ),
    );
  }
}
