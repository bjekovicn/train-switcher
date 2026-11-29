import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/core/config/dependencies_config.dart';
import '/ui/menu/state/menu/menu_cubit.dart';
import '/ui/menu/widgets/menu_view.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocProvider(create: (_) => getIt<MenuCubit>(), child: const MenuView()),
    );
  }
}
