import 'package:cohortwire/cohortwire.dart';
import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ExampleApp());
}

class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  String? _nativeSdkVersion;

  @override
  void initState() {
    super.initState();
    Cohortwire.nativeSdkVersion().then((version) {
      if (mounted) setState(() => _nativeSdkVersion = version);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Cohortwire example')),
        body: ListView(
          children: [
            const ListTile(
              title: Text('Plugin version'),
              subtitle: Text(Cohortwire.pluginVersion),
            ),
            ListTile(
              key: const Key('native-sdk-version'),
              title: const Text('Native SDK version'),
              subtitle: Text(_nativeSdkVersion ?? 'none'),
            ),
          ],
        ),
      ),
    );
  }
}
