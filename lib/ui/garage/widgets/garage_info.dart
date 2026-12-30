import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/garage/state/garage_cubit.dart';
import '/ui/garage/state/garage_state.dart';
import '/ui/garage/widgets/flag/flag_icon.dart';
import '/ui/garage/widgets/garage_need.dart';
import '/ui/shared/extensions/locomotive_texts.dart';
import '/ui/shared/widgets/buttons/big_button.dart';

/// Name (with the flag of a national locomotive), horn and start speed, a few facts about it; under them the Choose
/// button, or what unlocks it. The height is the same for all of them, so the list below does not jump.
class GarageInfo extends StatelessWidget {
  const GarageInfo({super.key});

  @override
  Widget build(BuildContext context) {
    final GarageCubit cubit = context.read<GarageCubit>();
    final GarageState s = context.watch<GarageCubit>().state;
    final Locomotive l = s.loco;
    final TextTheme t = context.textTheme;
    final String? country = l.country;
    return Column(
      children: [
        SizedBox(
          height: 108,
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (country != null) ...[FlagIcon(code: country), const SizedBox(width: 8)],
                  Flexible(
                    child: Text(l.name(context.l10n), style: t.titleLarge, overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
              Text(
                [l.hornName(context.l10n), if (l.startKmh > 0) context.l10n.garageStartsAt(l.startKmh)].join(' · '),
                style: t.bodySmall?.copyWith(color: context.colors.textMuted),
              ),
              const SizedBox(height: 2),
              Text(
                l.fact(context.l10n),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: t.bodySmall?.copyWith(color: context.colors.text, fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: !s.isOwned
              ? const GarageNeed()
              : s.selected == l
              ? SizedBox(
                  height: 50,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle_rounded, size: 24, color: context.colors.success),
                      const SizedBox(width: 8),
                      Text(context.l10n.garageDriving, style: t.titleMedium?.copyWith(color: context.colors.success)),
                    ],
                  ),
                )
              : BigButton(label: context.l10n.garageChoose, height: 50, primary: true, onPressed: cubit.choose),
        ),
      ],
    );
  }
}
