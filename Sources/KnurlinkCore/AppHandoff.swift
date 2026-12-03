import Foundation

public struct AppHandoff: Sendable {
    public let bundleID: String
    public let host: String
    private let scheme: String
    private let excludedFirstSegments: Set<String>

    public static let all: [AppHandoff] = [
        AppHandoff(
            bundleID: "com.linear",
            host: "linear.app",
            scheme: "linear",
            excludedFirstSegments: [
                "about", "blog", "careers", "changelog", "contact", "customers", "developers",
                "docs", "download", "features", "integrations", "legal", "login", "method",
                "now", "pricing", "privacy", "security", "signup", "terms",
            ]
        ),
    ]

    public static func forBundleID(_ bundleID: String) -> AppHandoff? {
        all.first { $0.bundleID == bundleID }
    }

    public func appURL(for url: URL) -> URL? {
        guard let urlHost = url.host,
              DomainMatcher.normalize(urlHost) == host,
              let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        else { return nil }
        let path = components.percentEncodedPath.drop { $0 == "/" }
        guard let firstSegment = path.split(separator: "/").first,
              !excludedFirstSegments.contains(firstSegment.lowercased())
        else { return nil }
        var target = "\(scheme)://\(host)/\(path)"
        if let query = components.percentEncodedQuery { target += "?\(query)" }
        if let fragment = components.percentEncodedFragment { target += "#\(fragment)" }
        return URL(string: target)
    }
}
