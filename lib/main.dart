import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenhub/app/app_bloc_observer.dart';
import 'package:greenhub/app/di.dart';
import 'package:greenhub/app/greenhub_app.dart';
import 'package:greenhub/features/session/session_cubit.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Bloc.observer = const AppBlocObserver();
  await configureDependencies();

  // Автологін: SessionCubit відновлює збережену сесію ще до першого кадру,
  // тож стартовий екран обирається одразу (без «миготіння» входу).
  await getIt<SessionCubit>().restore();

  runApp(const GreenHubApp());
}
