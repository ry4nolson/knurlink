import XCTest
@testable import KnurlinkCore

final class AppHandoffTests: XCTestCase {
    private let linear = AppHandoff.forBundleID("com.linear")!

    private func appURL(_ string: String) -> String? {
        linear.appURL(for: URL(string: string)!)?.absoluteString
    }

    func testLinearLinksSwapTheSchemeAndKeepHostAndPath() {
        XCTAssertEqual(appURL("https://linear.app/acme/issue/ENG-123/fix-the-thing"), "linear://linear.app/acme/issue/ENG-123/fix-the-thing")
        XCTAssertEqual(appURL("https://www.linear.app/acme/project/launch-abc123"), "linear://linear.app/acme/project/launch-abc123")
    }

    func testQueryAndFragmentCarryOver() {
        XCTAssertEqual(
            appURL("https://linear.app/acme/issue/ENG-1?noRedirect=1#comment-a1b2"),
            "linear://linear.app/acme/issue/ENG-1?noRedirect=1#comment-a1b2"
        )
    }

    func testPercentEncodingSurvives() {
        XCTAssertEqual(appURL("https://linear.app/acme/view/my%20view"), "linear://linear.app/acme/view/my%20view")
    }

    func testOtherHostsAndSubdomainsAreLeftAlone() {
        XCTAssertNil(appURL("https://uploads.linear.app/abc/file.png"))
        XCTAssertNil(appURL("https://notlinear.app/acme/issue/ENG-1"))
        XCTAssertNil(appURL("https://github.com/acme/issue/ENG-1"))
    }

    func testMarketingPagesAndTheBareDomainStayInTheBrowser() {
        XCTAssertNil(appURL("https://linear.app"))
        XCTAssertNil(appURL("https://linear.app/"))
        XCTAssertNil(appURL("https://linear.app/docs/triage"))
        XCTAssertNil(appURL("https://linear.app/Changelog/2026-11-20"))
        XCTAssertNil(appURL("https://linear.app/pricing"))
    }

    func testUnknownBundleHasNoHandoff() {
        XCTAssertNil(AppHandoff.forBundleID("com.google.Chrome"))
    }
}
