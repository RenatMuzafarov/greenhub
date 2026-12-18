import 'package:greenhub/counter/counter_command.dart';
import 'package:greenhub/counter/counter_display.dart';
import 'package:greenhub/counter/history_list.dart';
import 'package:material_ui/material_ui.dart';

class CounterScreen extends StatefulWidget {
  const CounterScreen({super.key});

  @override
  State<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<String> _history = [];
  int _counter = 0;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final command = CounterCommand.parse(_controller.text);
    switch (command) {
      case AddCommand(:final value):
        setState(() {
          _counter += value;
          _error = null;
          _history.insert(0, '${value >= 0 ? '+' : ''}$value → $_counter');
        });
        _controller.clear();
      case ResetCommand():
        setState(() {
          _counter = 0;
          _error = null;
          _history.insert(0, '${CounterCommand.resetPhrase} → 0');
        });
        _controller.clear();
      case InvalidCommand(:final message):
        setState(() => _error = message);
        _showError(message);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('GreenHub · Лічильник')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CounterDisplay(value: _counter),
              const SizedBox(height: 24),
              TextField(
                key: const Key('counterInput'),
                controller: _controller,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                decoration: InputDecoration(
                  labelText: 'Число або команда',
                  hintText: 'Напр. 5, -3 або ${CounterCommand.resetPhrase}',
                  errorText: _error,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const Key('applyButton'),
                onPressed: _submit,
                icon: const Icon(Icons.check),
                label: const Text('Застосувати'),
              ),
              const SizedBox(height: 16),
              Expanded(child: HistoryList(items: _history)),
            ],
          ),
        ),
      ),
    );
  }
}
