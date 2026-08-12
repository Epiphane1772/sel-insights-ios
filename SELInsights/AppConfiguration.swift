import Foundation

enum AppConfiguration {
    static let baseURL = URL(string: "https://selinsights.selconsulting.io")!

    static func url(for destination: Destination) -> URL {
        baseURL.appending(path: destination.path)
    }
}
enum Destination: String, CaseIterable, Identifiable {
    case dashboard
    case newAnalysis
    case account
    case support

    var id: String { rawValue }

    var title: String {
        switch self {
        case .dashboard: "Dashboard"
        case .newAnalysis: "New analysis"
        case .account: "My account"
        case .support: "Support"
        }
    }

    var systemImage: String {
        switch self {
        case .dashboard: "chart.bar.xaxis"
        case .newAnalysis: "plus.magnifyingglass"
        case .account: "person.crop.circle"
        case .support: "questionmark.circle"
        }
    }

    var path: String {
        switch self {
        case .dashboard: "/dashboard"
        case .newAnalysis: "/sites/new"
        case .account: "/account"
        case .support: "/support"
        }
    }
}
