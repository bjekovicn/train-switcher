import 'package:material_ui/material_ui.dart';

import '/app/ride/domain/entities/gift_kind.dart';
import '/app/ride/domain/logic/ride_config.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/common/common_ticket.dart';
import '/ui/home/state/home_cubit.dart';
import '/ui/shared/extensions/game_texts.dart';
import '/ui/shared/widgets/gifts/gift_line.dart';

/// "Free power-up for your stash": pick one; the dialog closes with the pick and the ad follows.
class StashPickDialog extends StatelessWidget {
  const StashPickDialog({super.key});

  static const RideConfig _cfg = RideConfig();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: CommonTicket(
          padding: EdgeInsets.zero,
          child: Builder(
            builder: (context) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(context.l10n.stashAdLink, textAlign: TextAlign.center, style: context.textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    context.l10n.stashPickNote,
                    textAlign: TextAlign.center,
                    style: context.textTheme.bodySmall?.copyWith(color: context.colors.textMuted),
                  ),
                  const SizedBox(height: 10),
                  for (final GiftKind k in HomeCubit.stashPicks)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Material(
                        color: context.colors.panel,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => Navigator.of(context).pop(k),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
                            child: Row(
                              children: [
                                Expanded(
                                  child: GiftLine(kind: k, text: context.l10n.giftText(k, _cfg)),
                                ),
                                const SizedBox(width: 8),
                                Icon(Icons.play_circle_fill_rounded, size: 26, color: context.colors.success),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 4),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      context.l10n.noThanks,
                      style: context.textTheme.labelLarge?.copyWith(color: context.colors.textMuted),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
