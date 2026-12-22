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

  // The message codec gives nested values as Foundation collections with NSNull for null.
  func testNestedValuesPassThroughUnchanged() throws {
    let nested: [String: Any?] = [
      "price": NSNumber(value: 9.99),
      "count": NSNumber(value: 3),
      "flag": NSNumber(value: true),
      "list": [NSNumber(value: 1), NSNull(), ["k": NSNumber(value: false)] as NSDictionary] as NSArray,
      "map": ["inner": ["deep": "yes"] as NSDictionary, "gone": NSNull()] as NSDictionary,
    ]
    let converted = try XCTUnwrap(CohortwirePlugin.nativeParameters(nested))
    XCTAssertEqual(converted["price"] as? Double, 9.99)
    XCTAssertEqual(converted["count"] as? Int, 3)
    XCTAssertEqual(converted["flag"] as? Bool, true)
    let list = try XCTUnwrap(converted["list"] as? [Any])
    XCTAssertEqual(list.count, 3)
    XCTAssertTrue(list[1] is NSNull)
    XCTAssertEqual((list[2] as? [String: Any])?["k"] as? Bool, false)
    let map = try XCTUnwrap(converted["map"] as? [String: Any])
    XCTAssertEqual((map["inner"] as? [String: Any])?["deep"] as? String, "yes")
    XCTAssertTrue(map["gone"] is NSNull)
  }
}
