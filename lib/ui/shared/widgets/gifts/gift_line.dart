import 'package:material_ui/material_ui.dart';

import '/app/ride/domain/entities/gift_kind.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/shared/widgets/gifts/gift_icon.dart';

/// One gift: its icon, as on the track, and what it does.
class GiftLine extends StatelessWidget {
  const GiftLine({required this.kind, required this.text, super.key});

  final GiftKind kind;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GiftIcon(kind, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: context.textTheme.bodyMedium?.copyWith(color: context.colors.text)),
          ),
        ],
      ),
    );
  }
}
