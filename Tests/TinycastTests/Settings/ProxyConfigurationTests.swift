import Foundation
import Testing

@testable import Tinycast

struct ProxyConfigurationTests {
    @Test(arguments: ProxyConfiguration.Kind.allCases)
    func kindAndEndpointSurvive(_ kind: ProxyConfiguration.Kind) throws {
        let proxy = try #require(
            ProxyConfiguration(
                kind: kind, host: " 127.0.0.1 ", port: 7890, username: nil, password: nil))
        #expect(proxy.kind == kind)
        #expect(proxy.host == "127.0.0.1")
        #expect(proxy.port == 7890)
    }

    @Test func credentialsAreTrimmedAndAnEmptyPasswordBecomesNil() throws {
        let authenticated = try #require(
            ProxyConfiguration(
                kind: .http, host: "proxy.local", port: 8080, username: " user ",
                password: "pass"))
        #expect(authenticated.username == "user")
        #expect(authenticated.password == "pass")

        let anonymous = try #require(
            ProxyConfiguration(
                kind: .http, host: "proxy.local", port: 8080, username: nil, password: ""))
        #expect(anonymous.username == nil)
        #expect(anonymous.password == nil)
    }

    @Test(arguments: [" ", "proxy.local/path", "proxy.local?x", "proxy.local#x", "proxy.local@x"])
    func anInvalidHostIsRejected(_ host: String) {
        #expect(
            ProxyConfiguration(
                kind: .http, host: host, port: 8080, username: nil, password: nil) == nil)
    }

    @Test(arguments: [0, 65_536, 70_000])
    func anOutOfRangePortIsRejected(_ port: Int) {
        #expect(
            ProxyConfiguration(
                kind: .http, host: "proxy.local", port: port, username: nil, password: nil) == nil)
    }

    @Test func serverTextSplitsIntoHostAndPort() throws {
        let server = try #require(ProxyConfiguration.serverParts(from: "2.27.16.115:11080"))
        #expect(server.host == "2.27.16.115")
        #expect(server.port == 11080)
    }

    @Test func aHostNameAndAnIPv6LiteralParse() throws {
        let hostName = try #require(ProxyConfiguration.serverParts(from: "proxy.local:1080"))
        #expect(hostName.host == "proxy.local")

        let ipv6 = try #require(ProxyConfiguration.serverParts(from: "[::1]:1080"))
        #expect(ipv6.host == "::1")
    }

    @Test(arguments: ["proxy.local", "proxy.local:8080/path", "proxy.local:70000", "proxy.local:0", ""])
    func invalidServerTextIsRejected(_ text: String) {
        #expect(ProxyConfiguration.serverParts(from: text) == nil)
    }

    @Test func kindDefaultPortsAreRight() {
        #expect(ProxyConfiguration.Kind.http.defaultPort == 80)
        #expect(ProxyConfiguration.Kind.https.defaultPort == 443)
        #expect(ProxyConfiguration.Kind.socks5.defaultPort == 1080)
    }
}
