import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/core/config/dependencies_config.dart';
import '/ui/suggestions/state/suggestion/suggestion_cubit.dart';
import '/ui/suggestions/widgets/suggestions_view.dart';

class SuggestionsScreen extends StatelessWidget {
  const SuggestionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => getIt<SuggestionCubit>(), child: const SuggestionsView());
  }
}
