import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/core/config/dependencies_config.dart';
import '/ui/stats/state/stats/stats_cubit.dart';
import '/ui/stats/widgets/stats_view.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => getIt<StatsCubit>(), child: const StatsView());
  }
}
