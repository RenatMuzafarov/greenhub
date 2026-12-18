import 'package:greenhub/app/app_dependencies.dart';
import 'package:greenhub/app/greenhub_app.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dependencies = await AppDependencies.create();
  runApp(GreenHubApp(dependencies: dependencies));
}
