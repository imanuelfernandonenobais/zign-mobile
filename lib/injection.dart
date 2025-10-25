import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:zign/injection.config.dart';

final getIt = GetIt.instance;

@injectableInit
Future<void> configureDependencies() async => getIt.init();