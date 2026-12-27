import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// Under the leaderboard: why some players are missing (Play Games lists only public profiles, and a new profile is
/// private) and where to make the own profile public.
class LeaderboardPublicNote extends StatelessWidget {
  const LeaderboardPublicNote({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6, bottom: 4),
    child: Text(
      context.l10n.lbPublicNote,
      textAlign: TextAlign.center,
      style: context.textTheme.bodySmall?.copyWith(color: context.colors.textMuted),
    ),
  );
}
