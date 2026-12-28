import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/common/common_flap.dart';
import '/ui/common/common_plate.dart';

/// The sign at the start of a chapter on the map: its name and its stars, or a lock while it waits.
class ChapterSign extends StatelessWidget {
  const ChapterSign({required this.name, required this.stars, required this.locked, super.key});

  final String name;

  /// Stars won in this chapter, of 30.
  final int stars;
  final bool locked;

  @override
  Widget build(BuildContext context) => CommonPlate(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(name, maxLines: 1, style: context.textTheme.titleMedium),
            ),
          ),
          const SizedBox(width: 10),
          if (locked)
            Icon(Icons.lock_rounded, color: context.colors.textMuted, size: 22)
          else ...[
            Icon(Icons.star_rounded, color: context.colors.accent, size: 20),
            const SizedBox(width: 4),
            CommonFlap('$stars/30', style: context.textTheme.titleSmall!),
          ],
        ],
      ),
    ),
  );
}
