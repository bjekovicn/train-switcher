import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/daily/domain/logic/daily_reward.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/common/common_ticket.dart';
import '/ui/home/state/home_cubit.dart';
import '/ui/home/state/home_state.dart';
import '/ui/home/widgets/reward/week_strip.dart';
import '/ui/shared/widgets/buttons/ad_button.dart';
import '/ui/shared/widgets/buttons/big_button.dart';

/// The daily reward, once a day on home: the 7 days, "Take it" and, when ads can play, "Double the items". After one
/// missed day it first offers to save the streak with a rewarded ad (at most once a week) or to start from day 1.
class DailyRewardDialog extends StatefulWidget {
  const DailyRewardDialog({required this.onTake, this.onDouble, this.onSave, super.key});

  final VoidCallback onTake;

  /// A rewarded ad for twice the items.
  final VoidCallback? onDouble;

  /// A rewarded ad that keeps the streak.
  final VoidCallback? onSave;

  @override
  State<DailyRewardDialog> createState() => _DailyRewardDialogState();
}

class _DailyRewardDialogState extends State<DailyRewardDialog> {
  bool _restart = false;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: CommonTicket(
          padding: EdgeInsets.zero,
          child: BlocBuilder<HomeCubit, HomeState>(
            builder: (context, s) {
              final int? save = _restart || widget.onSave == null ? null : s.streakSave;
              final int day = save ?? s.rewardDue ?? 1;
              final TextStyle? muted = context.textTheme.bodyMedium?.copyWith(color: context.colors.textMuted);
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      save != null
                          ? context.l10n.streakMissedTitle
                          : day == DailyReward.chestDay
                          ? context.l10n.dailyChestTitle
                          : context.l10n.dailyTitle(day),
                      style: context.textTheme.headlineSmall?.copyWith(color: context.colors.accent),
                    ),
                    const SizedBox(height: 10),
                    WeekStrip(day: day, taken: false),
                    const SizedBox(height: 12),
                    Text(
                      save != null
                          ? context.l10n.streakMissedText(save)
                          : context.l10n.dailyText(day % DailyReward.days.length + 1),
                      textAlign: TextAlign.center,
                      style: muted,
                    ),
                    const SizedBox(height: 12),
                    // side by side when they fit, one under the other on a narrow screen
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 10,
                      children: save != null
                          ? [
                              SizedBox(
                                width: 240,
                                child: AdButton(label: context.l10n.streakSave, onPressed: widget.onSave!),
                              ),
                              SizedBox(
                                width: 240,
                                child: BigButton(
                                  label: context.l10n.streakRestart,
                                  onPressed: () => setState(() => _restart = true),
                                ),
                              ),
                            ]
                          : [
                              SizedBox(
                                width: 240,
                                child: BigButton(
                                  label: context.l10n.dailyTake,
                                  primary: true,
                                  onPressed: widget.onTake,
                                ),
                              ),
                              if (widget.onDouble != null)
                                SizedBox(
                                  width: 240,
                                  child: AdButton(label: context.l10n.dailyDouble, onPressed: widget.onDouble!),
                                ),
                            ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
