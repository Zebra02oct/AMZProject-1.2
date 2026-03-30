// lib/examples/provider_setup_example.dart
// Contoh cara setup Provider untuk state management di main.dart

/*
EXAMPLE MAIN.DART WITH PROVIDER SETUP:

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fluterproject/models/counter_notifier.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CounterNotifier()),
        // Add more providers here as needed
        // ChangeNotifierProvider(create: (_) => UserNotifier()),
        // ChangeNotifierProvider(create: (_) => LocationNotifier()),
      ],
      child: MaterialApp(
        title: 'Flutter Demo',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        home: const MyHomePage(title: 'Flutter Demo Home Page'),
      ),
    );
  }
}

class MyHomePage extends StatelessWidget {
  final String title;

  const MyHomePage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text('You have pushed the button this many times:'),
            _CounterDisplay(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.read<CounterNotifier>().increment();
        },
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}

// Using Consumer widget for reactive updates
class _CounterDisplay extends StatelessWidget {
  const _CounterDisplay();

  @override
  Widget build(BuildContext context) {
    return Consumer<CounterNotifier>(
      builder: (context, counter, child) {
        return Text(
          '${counter.count}',
          style: Theme.of(context).textTheme.headlineMedium,
        );
      },
    );
  }
}
*/

// ALTERNATIVE: Using Provider.of (for one-time reads)
/*
int count = Provider.of<CounterNotifier>(context, listen: false).count;

// Or for listening to changes:
int count = Provider.of<CounterNotifier>(context, listen: true).count;
*/

// BEST PRACTICE: Always use Consumer or context.watch/read for better performance
/*
// context.watch - rebuilds when notifier changes (use in build)
final counter = context.watch<CounterNotifier>();

// context.read - read without listening (use in callbacks)
context.read<CounterNotifier>().increment();
*/

