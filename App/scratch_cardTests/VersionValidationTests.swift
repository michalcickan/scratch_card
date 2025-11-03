import Testing
@testable import scratch_card
@testable import API

@Suite("Version+Validation")
struct VersionValidationTests {

    @Test("isBigger: higher major version")
    func testHigherMajorVersion() async throws {
        let v = Version(ios: "7.0.0")
        #expect(v.isBigger(than: "6.5.9"))
    }

    @Test("isBigger: equal versions")
    func testEqualVersions() async throws {
        let v = Version(ios: "6.1.0")
        #expect(v.isBigger(than: "6.1.0"))
    }

    @Test("isBigger: lower minor version")
    func testLowerMinorVersion() async throws {
        let v = Version(ios: "6.1.0")
        #expect(!v.isBigger(than: "6.2.0"))
    }

    @Test("isBigger: shorter version string")
    func testShorterVersionString() async throws {
        let v = Version(ios: "7")
        #expect(v.isBigger(than: "6.1.2"))
    }

    @Test("isBigger: longer versus shorter")
    func testLongerVsShorter() async throws {
        let v = Version(ios: "6.1.2")
        #expect(v.isBigger(than: "6.1"))
        #expect(v.isBigger(than: "6"))
        #expect(!v.isBigger(than: "6.2"))
    }

    @Test("isBigger: much smaller version")
    func testMuchSmallerVersion() async throws {
        let v = Version(ios: "1.0.0")
        #expect(!v.isBigger(than: "6.0.0"))
    }

    @Test("isBigger: both empty")
    func testBothEmpty() async throws {
        let v = Version(ios: "")
        #expect(v.isBigger(than: ""))
    }

    @Test("isBigger: non-numeric parts are ignored")
    func testNonNumericIgnored() async throws {
        let v = Version(ios: "6.1.beta")
        #expect(v.isBigger(than: "6.1.0"))
        let v2 = Version(ios: "6.1.0")
        #expect(v2.isBigger(than: "6.1.beta"))
    }
}
