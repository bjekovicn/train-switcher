import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// Levels of the current mode on the pause screen: done ones in yellow, the current one marked.
class LevelList extends StatelessWidget {
  const LevelList({required this.labels, required this.current, super.key});

  final List<String> labels;
  final int current;

  @override
  Widget build(BuildContext context) {
    final TextTheme t = context.textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(color: context.colors.panel, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(context.l10n.levels, style: t.labelSmall?.copyWith(color: context.colors.textMuted)),
          const SizedBox(height: 8),
          for (int i = 0; i < labels.length; i++)
            SizedBox(
              height: 30,
              child: Row(
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    margin: const EdgeInsetsDirectional.only(end: 10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < current ? context.colors.accent : context.colors.background,
                      border: Border.all(color: i <= current ? context.colors.accent : context.colors.button, width: 2),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${i + 1}. ${labels[i]}',
                      style: t.bodyLarge?.copyWith(
                        color: i == current
                            ? context.colors.accent
                            : (i < current ? context.colors.text : context.colors.textMuted),
                      ),
                    ),
                  ),
                  Text(
                    i < current ? '✓' : (i == current ? context.l10n.levelNow : ''),
                    style: t.bodySmall?.copyWith(color: context.colors.textMuted),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
