import XCTest
@testable import SELInsights

final class NavigationPolicyTests: XCTestCase {
    func testProductionRoutesStayInsideApp() {
        XCTAssertTrue(NavigationPolicy.isInternal(URL(string: "https://selinsights.selconsulting.io/dashboard")!))
        XCTAssertTrue(NavigationPolicy.isInternal(URL(string: "https://selinsights.selconsulting.io/sites/new")!))
    }

    func testLookalikeAndInsecureHostsAreRejected() {
        XCTAssertFalse(NavigationPolicy.isInternal(URL(string: "https://selinsights.selconsulting.io.attacker.test/login")!))
        XCTAssertFalse(NavigationPolicy.isInternal(URL(string: "http://selinsights.selconsulting.io/login")!))
    }

    func testSupportedExternalSchemes() {
        XCTAssertTrue(NavigationPolicy.mayOpenExternally(URL(string: "mailto:support@selconsulting.io")!))
        XCTAssertTrue(NavigationPolicy.mayOpenExternally(URL(string: "https://checkout.stripe.com/example")!))
        XCTAssertFalse(NavigationPolicy.mayOpenExternally(URL(string: "javascript:alert(1)")!))
    }

    func testDestinationRoutes() {
        XCTAssertEqual(AppConfiguration.url(for: .dashboard).absoluteString, "https://selinsights.selconsulting.io/dashboard")
        XCTAssertEqual(AppConfiguration.url(for: .account).absoluteString, "https://selinsights.selconsulting.io/account")
    }
}
