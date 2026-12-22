import 'package:cohortwire/cohortwire.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

// The iOS SDK version pinned in ios/cohortwire/Package.swift; update both together.
const pinnedIosSdkVersion = '0.3.0';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the app links the pinned iOS SDK', (tester) async {
    expect(await Cohortwire.nativeSdkVersion(), pinnedIosSdkVersion);
  });
}
