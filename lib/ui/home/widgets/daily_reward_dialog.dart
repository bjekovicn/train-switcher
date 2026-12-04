import 'package:material_ui/material_ui.dart';

import '/app/daily/domain/daily_reward.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/home/widgets/week_strip.dart';
import '/ui/shared/widgets/big_button.dart';

/// The daily reward, once a day on home: the 7 days and "Take it".
class DailyRewardDialog extends StatelessWidget {
  const DailyRewardDialog({required this.day, required this.onTake, super.key});

  final int day;
  final VoidCallback onTake;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: context.colors.background,
      insetPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.dailyTitle(day),
                style: context.textTheme.headlineSmall?.copyWith(color: context.colors.accent),
              ),
              const SizedBox(height: 10),
              WeekStrip(day: day, taken: false),
              const SizedBox(height: 12),
              Text(
                context.l10n.dailyText(day % DailyReward.days.length + 1),
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium?.copyWith(color: context.colors.textMuted),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: 260,
                child: BigButton(label: context.l10n.dailyTake, primary: true, onPressed: onTake),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
