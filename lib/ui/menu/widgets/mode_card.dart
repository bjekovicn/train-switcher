import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/shared/widgets/big_button.dart';

class ModeCard extends StatelessWidget {
  const ModeCard({required this.title, required this.text, required this.best, required this.onPlay, super.key});

  final String title;
  final String text;
  final int best;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final TextTheme t = context.textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: context.colors.panel, borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: t.titleLarge)),
              Text(context.l10n.bestScore(best), style: t.bodyMedium?.copyWith(color: context.colors.accent)),
            ],
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 38,
            child: Text(text, style: t.bodySmall?.copyWith(color: context.colors.textMuted)),
          ),
          const SizedBox(height: 10),
          BigButton(label: context.l10n.play, primary: true, onPressed: onPlay),
        ],
      ),
    );
  }
}
