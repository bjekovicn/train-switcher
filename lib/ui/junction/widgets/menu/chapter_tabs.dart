import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/common/common_panel.dart';
import '/ui/shared/extensions/junction_texts.dart';

/// The three chapters and the extra lines, one of them open.
class ChapterTabs extends StatelessWidget {
  const ChapterTabs({required this.tab, required this.onTab, super.key});

  final int tab;
  final ValueChanged<int> onTab;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < 4; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Semantics(
              selected: i == tab,
              button: true,
              child: CommonPanel(
                color: i == tab ? context.colors.accent : context.colors.panel,
                radius: 10,
                onTap: () => onTab(i),
                child: SizedBox(
                  height: 42,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        context.l10n.junctionChapter(i),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.labelMedium?.copyWith(
                          color: i == tab ? context.colors.onAccent : context.colors.text,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
