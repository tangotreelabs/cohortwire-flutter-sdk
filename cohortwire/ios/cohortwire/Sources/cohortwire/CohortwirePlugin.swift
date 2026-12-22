import Flutter
@_spi(CohortwireInternal) import CohortwireSDK
import UIKit

public final class CohortwirePlugin: NSObject, FlutterPlugin, CohortwireHostApi {
  public static func register(with registrar: FlutterPluginRegistrar) {
    CohortwireHostApiSetup.setUp(binaryMessenger: registrar.messenger(), api: CohortwirePlugin())
  }

  // The SDK's methods return at once and are thread-safe, so the calls that arrive on the main
  // thread go straight through.

  func configure(
    apiKey: String,
    logLevel: LogLevelMessage,
    customerUserId: String?,
    wrapperVersion: String
  ) throws {
    Cohortwire.shared.configure(
      apiKey: apiKey,
      logLevel: Self.logLevel(logLevel),
      customerUserId: customerUserId,
      wrapperVersion: wrapperVersion
    )
  }

  func sendEvent(type: String, name: String?, parameters: [String: Any?]?) throws {
    guard let eventType = EventType(rawValue: type) else {
      // Only reachable when the Dart side lists a type this SDK version doesn't have.
      NSLog("Cohortwire: event type %@ is not supported by this SDK version; the event was not sent.", type)
      return
    }
    Cohortwire.shared.sendEvent(eventType, name: name, parameters: Self.nativeParameters(parameters))
  }

  func setCustomerUserId(customerUserId: String?) throws {
    Cohortwire.shared.setCustomerUserId(customerUserId)
  }

  func getCohortwireId() throws -> String? {
    Cohortwire.shared.getCohortwireId()
  }

  func isSdkDisabled() throws -> Bool {
    Cohortwire.shared.isSdkDisabled()
  }

  func nativeSdkVersion() throws -> String? {
    Cohortwire.sdkVersion
  }

  static func logLevel(_ level: LogLevelMessage) -> LogLevel {
    switch level {
    case .off: return .off
    case .error: return .error
    case .info: return .info
    case .debug: return .debug
    }
  }

  // Nested lists and maps already arrive as Foundation collections with NSNull for null, which
  // the SDK reads as they are; only the top level holds Swift optionals.
  static func nativeParameters(_ parameters: [String: Any?]?) -> [String: Any]? {
    parameters?.mapValues { $0 ?? NSNull() }
  }
}
