import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/core/config/app_routes.dart';
import '/core/config/dependencies_config.dart';
import '/core/gen/l10n/app_localizations.dart';
import '/core/theme/app_theme.dart';
import '/ui/endless/screens/endless_screen.dart';
import '/ui/menu/screens/menu_screen.dart';
import '/ui/ride/screens/ride_screen.dart';
import '/ui/shared/state/settings/settings_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The game is played in landscape only, full screen.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  await configureDependencies();
  runApp(const SwitchmanApp());
}

class SwitchmanApp extends StatelessWidget {
  const SwitchmanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [BlocProvider(create: (_) => getIt<SettingsCubit>())],
      child: MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        localizationsDelegates: [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
        supportedLocales: AppLocalizations.supportedLocales,
        initialRoute: AppRoutes.menu,
        routes: {
          AppRoutes.menu: (_) => const MenuScreen(),
          AppRoutes.endless: (_) => const EndlessScreen(),
          AppRoutes.ride: (_) => const RideScreen(),
        },
      ),
    );
  }
}
