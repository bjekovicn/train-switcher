import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/core/config/dependencies_config.dart';
import '/ui/junction/state/junction_menu/junction_menu_cubit.dart';
import '/ui/junction/widgets/menu/junction_menu_view.dart';

/// The Junction menu, in portrait: the daily level, the chapters and their levels.
class JunctionMenuScreen extends StatelessWidget {
  const JunctionMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocProvider(create: (_) => getIt<JunctionMenuCubit>(), child: const JunctionMenuView()),
    );
  }
}
