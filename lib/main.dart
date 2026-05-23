// import 'package:flutter/material.dart';
// import 'package:sentry_flutter/sentry_flutter.dart';
//
// Future<void> main() async {
//   await SentryFlutter.init(
//     (options) {
//       options.dsn = 'https://8ddbdb99ccc9e999bc319b5ec2e27bb5@o4510995698286592.ingest.us.sentry.io/4510995698417664';
//       // Adds request headers and IP for users, for more info visit:
//       // https://docs.sentry.io/platforms/dart/guides/flutter/data-management/data-collected/
//       options.sendDefaultPii = true;
//       options.enableLogs = true;
//       // Set tracesSampleRate to 1.0 to capture 100% of transactions for tracing.
//       // We recommend adjusting this value in production.
//       options.tracesSampleRate = 1.0;
//       // The sampling rate for profiling is relative to tracesSampleRate
//       // Setting to 1.0 will profile 100% of sampled transactions:
//       options.profilesSampleRate = 1.0;
//       // Configure Session Replay
//       options.replay.sessionSampleRate = 0.1;
//       options.replay.onErrorSampleRate = 1.0;
//     },
//     appRunner: () => runApp(SentryWidget(child: const MyApp())),
//   );
//   // TODO: Remove this line after sending the first sample event to sentry.
//   await Sentry.captureException(StateError('This is a sample exceptionnn.'));
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   // This widget is the root of your application.
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Flutter Demo',
//       theme: ThemeData(
//         // This is the theme of your application.
//         //
//         // TRY THIS: Try running your application with "flutter run". You'll see
//         // the application has a purple toolbar. Then, without quitting the app,
//         // try changing the seedColor in the colorScheme below to Colors.green
//         // and then invoke "hot reload" (save your changes or press the "hot
//         // reload" button in a Flutter-supported IDE, or press "r" if you used
//         // the command line to start the app).
//         //
//         // Notice that the counter didn't reset back to zero; the application
//         // state is not lost during the reload. To reset the state, use hot
//         // restart instead.
//         //
//         // This works for code too, not just values: Most code changes can be
//         // tested with just a hot reload.
//         colorScheme: .fromSeed(seedColor: Colors.deepPurple),
//       ),
//       home: const MyHomePage(title: 'Flutter Demo Home Page'),
//     );
//   }
// }
//
// class MyHomePage extends StatefulWidget {
//   const MyHomePage({super.key, required this.title});
//
//   // This widget is the home page of your application. It is stateful, meaning
//   // that it has a State object (defined below) that contains fields that affect
//   // how it looks.
//
//   // This class is the configuration for the state. It holds the values (in this
//   // case the title) provided by the parent (in this case the App widget) and
//   // used by the build method of the State. Fields in a Widget subclass are
//   // always marked "final".
//
//   final String title;
//
//   @override
//   State<MyHomePage> createState() => _MyHomePageState();
// }
//
// class _MyHomePageState extends State<MyHomePage> {
//   int _counter = 0;
//
//   void _incrementCounter() {
//     setState(() {
//       // This call to setState tells the Flutter framework that something has
//       // changed in this State, which causes it to rerun the build method below
//       // so that the display can reflect the updated values. If we changed
//       // _counter without calling setState(), then the build method would not be
//       // called again, and so nothing would appear to happen.
//       _counter++;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     // This method is rerun every time setState is called, for instance as done
//     // by the _incrementCounter method above.
//     //
//     // The Flutter framework has been optimized to make rerunning build methods
//     // fast, so that you can just rebuild anything that needs updating rather
//     // than having to individually change instances of widgets.
//     return Scaffold(
//       appBar: AppBar(
//         // TRY THIS: Try changing the color here to a specific color (to
//         // Colors.amber, perhaps?) and trigger a hot reload to see the AppBar
//         // change color while the other colors stay the same.
//         backgroundColor: Theme.of(context).colorScheme.inversePrimary,
//         // Here we take the value from the MyHomePage object that was created by
//         // the App.build method, and use it to set our appbar title.
//         title: Text(widget.title),
//       ),
//       body: Center(
//         // Center is a layout widget. It takes a single child and positions it
//         // in the middle of the parent.
//         child: Column(
//           // Column is also a layout widget. It takes a list of children and
//           // arranges them vertically. By default, it sizes itself to fit its
//           // children horizontally, and tries to be as tall as its parent.
//           //
//           // Column has various properties to control how it sizes itself and
//           // how it positions its children. Here we use mainAxisAlignment to
//           // center the children vertically; the main axis here is the vertical
//           // axis because Columns are vertical (the cross axis would be
//           // horizontal).
//           //
//           // TRY THIS: Invoke "debug painting" (choose the "Toggle Debug Paint"
//           // action in the IDE, or press "p" in the console), to see the
//           // wireframe for each widget.
//           mainAxisAlignment: .center,
//           children: [
//             const Text('You have pushed the button this many times:'),
//             Text(
//               '$_counter',
//               style: Theme.of(context).textTheme.headlineMedium,
//             ),
//           ],
//         ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         // onPressed: _incrementCounter,
//         onPressed: () {
//           throw StateError('This is my test exception, SATYAM KUMAR');
//         },
//         tooltip: 'Increment',
//         child: const Icon(Icons.add),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'spin_wheel2.dart';
import 'spin_wheel3.dart';
import 'spin_wheel5.dart';
import 'spin_wheel6.dart';
import 'spin_wheel_screen.dart';

void main() {
  // runApp(const MyApp());
  runApp(
    ChangeNotifierProvider(create: (_) => CounterProvider(), child: MyApp()),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Concepts',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      // home: const MyHomePage(),
      // home: const PremiumSpinWheelScreen(),
      // home: const LuckyWheelApp(),
      home: ButtonsMenuScreen(),
    );
  }
}

class ButtonsMenuScreen extends StatelessWidget {
  const ButtonsMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Menu"),
        backgroundColor: const Color(0xFF1A0033),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0A0A0F), Color(0xFF1A0033)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Premium Features",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 40),

                // 5 Beautiful Buttons in Column
                _buildMenuButton(
                  context,
                  "Spin 1",
                  Colors.blue,
                  () => const PremiumSpinWheelScreen(),
                ),
                const SizedBox(height: 16),
                _buildMenuButton(
                  context,
                  "Spin 2",
                  Colors.purple,
                  () => const LuckyWheelApp(),
                ),
                const SizedBox(height: 16),
                _buildMenuButton(
                  context,
                  "Spin 3",
                  Colors.green,
                  () => const LuckyWheelApp3(),
                ),
                const SizedBox(height: 16),
                _buildMenuButton(
                  context,
                  "Spin 5",
                  Colors.orange,
                  () => const SpinWheelApp(),
                ),
                const SizedBox(height: 16),
                _buildMenuButton(
                  context,
                  "Spin 6",
                  Colors.teal,
                  () => const SpinWheel6App(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuButton(
    BuildContext context,
    String title,
    Color color,
    Widget Function() screen,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 75,
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => screen()),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: color.withOpacity(0.9),
          foregroundColor: Colors.white,
          elevation: 8,
          shadowColor: color.withOpacity(0.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Concepts')),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(context.watch<CounterProvider>().count.toString()),
          ElevatedButton(
            onPressed: () {
              context.read<CounterProvider>().increment();
            },
            child: Text("Increment"),
          ),
        ],
      ),
    );
  }
}

class CounterProvider extends ChangeNotifier {
  int _count = 0;

  int get count => _count;

  void increment() {
    _count++;
    notifyListeners(); // 🔥 VERY IMPORTANT
  }
}
