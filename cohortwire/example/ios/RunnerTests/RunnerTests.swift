import CohortwireSDK
import XCTest

@testable import cohortwire

final class RunnerTests: XCTestCase {
  func testLogLevelsMapOneToOne() {
    XCTAssertEqual(CohortwirePlugin.logLevel(.off), .off)
    XCTAssertEqual(CohortwirePlugin.logLevel(.error), .error)
    XCTAssertEqual(CohortwirePlugin.logLevel(.info), .info)
    XCTAssertEqual(CohortwirePlugin.logLevel(.debug), .debug)
  }

  func testNativeSdkVersionIsTheLinkedSdk() throws {
    XCTAssertEqual(try CohortwirePlugin().nativeSdkVersion(), Cohortwire.sdkVersion)
  }

  func testTopLevelNullBecomesNSNull() throws {
    let converted = try XCTUnwrap(CohortwirePlugin.nativeParameters(["a": nil, "b": "x"]))
    XCTAssertTrue(converted["a"] is NSNull)
    XCTAssertEqual(converted["b"] as? String, "x")
    XCTAssertNil(CohortwirePlugin.nativeParameters(nil))
  }
}
