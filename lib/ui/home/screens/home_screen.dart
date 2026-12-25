import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/reminder/domain/entities/reminder_text_entity.dart';
import '/core/config/dependencies_config.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/home/state/home_cubit.dart';
import '/ui/home/widgets/home_view.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocProvider(
        create: (_) => getIt<HomeCubit>(
          param1: ReminderTextEntity(
            title: context.l10n.reminderTitle,
            body: context.l10n.reminderBody,
            channel: context.l10n.reminderChannel,
          ),
        ),
        child: const HomeView(),
      ),
    );
  }
}
