import 'package:greenhub/counter/counter_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const GreenHubApp());
}

class GreenHubApp extends StatelessWidget {
  const GreenHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GreenHub',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const CounterScreen(),
    );
  }
}
