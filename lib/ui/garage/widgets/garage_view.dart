import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/garage/state/garage_cubit.dart';
import '/ui/garage/state/garage_state.dart';
import '/ui/garage/widgets/garage_cards.dart';
import '/ui/garage/widgets/garage_info.dart';
import '/ui/garage/widgets/garage_stage.dart';
import '/ui/shared/widgets/buttons/round_icon_button.dart';
import '/ui/shared/widgets/layout/menu_stage.dart';

/// The garage, in portrait: the locomotive on a big stage, what it is and how to unlock it, and every locomotive in a
/// list of cards at the bottom.
class GarageView extends StatelessWidget {
  const GarageView({super.key});

  @override
  Widget build(BuildContext context) {
    final GarageState s = context.watch<GarageCubit>().state;
    final TextTheme t = context.textTheme;
    return Scaffold(
      backgroundColor: context.colors.background,
      body: MenuStage(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: Column(
            children: [
              Row(
                children: [
                  RoundIconButton(
                    icon: Icons.arrow_back_rounded,
                    label: context.l10n.back,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        text: context.l10n.garageTitle,
                        children: [
                          TextSpan(
                            text: '   ${s.index + 1} / ${Locomotive.values.length}',
                            style: t.labelMedium?.copyWith(color: context.colors.textMuted),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                      style: t.titleLarge,
                    ),
                  ),
                  const SizedBox(width: 44),
                ],
              ),
              const SizedBox(height: 14),
              const GarageStage(),
              const SizedBox(height: 12),
              const GarageInfo(),
              const SizedBox(height: 10),
              const Expanded(child: GarageCards()),
              const SizedBox(height: 6),
              Text(
                context.l10n.garageCount(s.owned.length, Locomotive.values.length),
                style: t.bodySmall?.copyWith(color: context.colors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
