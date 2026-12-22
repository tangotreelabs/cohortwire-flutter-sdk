import 'package:cohortwire/cohortwire.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

// The iOS SDK version pinned in ios/cohortwire/Package.swift and bundled in ios/Frameworks; update
// them together.
const pinnedIosSdkVersion = '0.3.0';

// No test calls configure, so nothing is sent to Cohortwire.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the app links the pinned iOS SDK', (tester) async {
    expect(await Cohortwire.nativeSdkVersion(), pinnedIosSdkVersion);
  });

  testWidgets('the install id is available before configure', (tester) async {
    expect(
      await Cohortwire.getCohortwireId(),
      matches(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
        ),
      ),
    );
  });

  testWidgets('the SDK is not disabled before configure', (tester) async {
    expect(await Cohortwire.isSdkDisabled(), isFalse);
  });
}
