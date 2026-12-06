import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/locomotive.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/garage/state/garage/garage_cubit.dart';
import '/ui/garage/state/garage/garage_state.dart';
import '/ui/garage/widgets/flag_icon.dart';
import '/ui/garage/widgets/garage_need.dart';
import '/ui/shared/extensions/locomotive_texts.dart';

/// Name (with the flag of a national locomotive), horn and start speed, a short fact; on the right the Choose
/// button, or what unlocks it.
class GarageInfo extends StatelessWidget {
  const GarageInfo({super.key});

  @override
  Widget build(BuildContext context) {
    final GarageCubit cubit = context.read<GarageCubit>();
    final GarageState s = context.watch<GarageCubit>().state;
    final Locomotive l = s.loco;
    final TextTheme t = context.textTheme;
    final String? country = l.country;
    return SizedBox(
      height: 78,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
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
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodySmall?.copyWith(color: context.colors.text, fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          SizedBox(
            width: 240,
            child: !s.isOwned
                ? const GarageNeed()
                : SizedBox(
                    height: 46,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: context.colors.accent,
                        foregroundColor: context.colors.onAccent,
                        disabledBackgroundColor: context.colors.success.withValues(alpha: 0.18),
                        disabledForegroundColor: context.colors.success,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: s.selected == l ? null : cubit.choose,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (s.selected == l) ...[const Icon(Icons.check_rounded, size: 20), const SizedBox(width: 6)],
                          Text(
                            s.selected == l ? context.l10n.garageDriving : context.l10n.garageChoose,
                            style: t.titleMedium?.copyWith(
                              color: s.selected == l ? context.colors.success : context.colors.onAccent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
