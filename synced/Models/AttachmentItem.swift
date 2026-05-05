import Foundation

enum AttachmentKind: String, Hashable {
    case provider
    case product
}

struct AttachmentItem: Identifiable, Hashable {
    let id: String
    let kind: AttachmentKind
    let name: String
    let detail: String?

    var token: String {
        switch kind {
        case .provider: return "@\(name)"
        case .product:  return "#\(id)"
        }
    }
}
