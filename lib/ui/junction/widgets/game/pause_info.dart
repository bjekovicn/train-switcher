import 'package:material_ui/material_ui.dart';

import '/app/junction/domain/entities/junction_level.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/shared/extensions/junction_texts.dart';

/// On the pause screen, instead of the endless levels: this level and its task.
class PauseInfo extends StatelessWidget {
  const PauseInfo({required this.level, super.key});

  final JunctionLevel level;

  @override
  Widget build(BuildContext context) {
    final TextTheme t = context.textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(context.l10n.junctionLevelTitle(level), style: t.headlineSmall),
        const SizedBox(height: 8),
        Text(
          context.l10n.junctionTask(level),
          textAlign: TextAlign.center,
          style: t.bodyLarge?.copyWith(color: context.colors.accent),
        ),
      ],
    );
  }
}
