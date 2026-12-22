import 'package:cohortwire/cohortwire.dart';
import 'package:flutter/material.dart';

const apiKey = String.fromEnvironment('COHORTWIRE_API_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (apiKey.isNotEmpty) {
    await Cohortwire.configure(apiKey: apiKey, logLevel: LogLevel.debug);
  }
  runApp(const ExampleApp());
}

class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  String? _nativeSdkVersion;
  String? _cohortwireId;
  bool? _sdkDisabled;
  String? _customerUserId;
  String _lastAction = 'none';

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final version = await Cohortwire.nativeSdkVersion();
    final id = await Cohortwire.getCohortwireId();
    final disabled = await Cohortwire.isSdkDisabled();
    if (!mounted) return;
    setState(() {
      _nativeSdkVersion = version;
      _cohortwireId = id;
      _sdkDisabled = disabled;
    });
  }

  void _sendPurchase() {
    Cohortwire.sendEvent(
      EventType.PURCHASE,
      parameters: {
        'product_id': 'pro_yearly',
        'price': 9.99,
        'currency': 'USD',
      },
    );
    setState(() => _lastAction = 'PURCHASE sent');
  }

  void _sendCustom() {
    Cohortwire.sendEvent(
      EventType.CUSTOM,
      name: 'example_button',
      parameters: {
        'screen': 'home',
        'tags': ['a', 'b'],
        'details': {'count': 2, 'enabled': true},
      },
    );
    setState(() => _lastAction = 'CUSTOM example_button sent');
  }

  void _toggleCustomerUserId() {
    final next = _customerUserId == null ? 'example-user-1' : null;
    Cohortwire.setCustomerUserId(next);
    setState(() {
      _customerUserId = next;
      _lastAction = next == null
          ? 'customer user id cleared'
          : 'customer user id set';
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Cohortwire example'),
          actions: [
            IconButton(icon: const Icon(Icons.refresh), onPressed: _refresh),
          ],
        ),
        body: ListView(
          children: [
            ListTile(
              title: const Text('API key'),
              subtitle: Text(
                apiKey.isEmpty
                    ? 'not set: run with --dart-define=COHORTWIRE_API_KEY=…'
                    : 'set',
              ),
            ),
            const ListTile(
              title: Text('Plugin version'),
              subtitle: Text(Cohortwire.pluginVersion),
            ),
            ListTile(
              key: const Key('native-sdk-version'),
              title: const Text('Native SDK version'),
              subtitle: Text(_nativeSdkVersion ?? 'none'),
            ),
            ListTile(
              title: const Text('Cohortwire id'),
              subtitle: Text(_cohortwireId ?? 'none'),
            ),
            ListTile(
              title: const Text('SDK disabled'),
              subtitle: Text('${_sdkDisabled ?? '…'}'),
            ),
            ListTile(
              title: const Text('Customer user id'),
              subtitle: Text(_customerUserId ?? 'none'),
            ),
            ListTile(
              title: const Text('Last action'),
              subtitle: Text(_lastAction),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  FilledButton(
                    onPressed: _sendPurchase,
                    child: const Text('Send PURCHASE'),
                  ),
                  FilledButton(
                    onPressed: _sendCustom,
                    child: const Text('Send CUSTOM'),
                  ),
                  OutlinedButton(
                    onPressed: _toggleCustomerUserId,
                    child: Text(
                      _customerUserId == null
                          ? 'Set customer user id'
                          : 'Clear customer user id',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
