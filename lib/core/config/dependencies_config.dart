import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import '/core/config/dependencies_config.config.dart';

/// Composition root: wires repositories and Blocs together.
final GetIt getIt = GetIt.instance;

@InjectableInit()
Future<void> configureDependencies() => getIt.init();
