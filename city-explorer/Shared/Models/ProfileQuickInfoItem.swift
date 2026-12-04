import Foundation

struct ProfileQuickInfoItem: Identifiable, Hashable {
    let id = UUID()
    let icon: String
    let title: String
    let value: String
    var link: URL? = nil
}
