import Foundation

enum MockCatalog {
    static let providers: [AttachmentItem] = [
        AttachmentItem(id: "PRV-001", kind: .provider, name: "Acme Supplies",       detail: "MX • Tier 1"),
        AttachmentItem(id: "PRV-002", kind: .provider, name: "Norte Logistics",     detail: "MX • Tier 2"),
        AttachmentItem(id: "PRV-003", kind: .provider, name: "Pacific Trading Co.", detail: "US • Tier 1"),
        AttachmentItem(id: "PRV-004", kind: .provider, name: "Bahía Distribuidora", detail: "MX • Tier 3"),
        AttachmentItem(id: "PRV-005", kind: .provider, name: "Global Parts Ltd.",   detail: "EU • Tier 1"),
        AttachmentItem(id: "PRV-006", kind: .provider, name: "Sierra Hardware",     detail: "MX • Tier 2"),
    ]

    static let products: [AttachmentItem] = [
        AttachmentItem(id: "SKU-1234", kind: .product, name: "Widget A",         detail: "Stock: 142"),
        AttachmentItem(id: "SKU-5678", kind: .product, name: "Bolt Pack M8",     detail: "Stock: 38"),
        AttachmentItem(id: "SKU-9012", kind: .product, name: "Cable Assembly",   detail: "Stock: 7"),
        AttachmentItem(id: "SKU-3456", kind: .product, name: "Hinge Kit",        detail: "Stock: 220"),
        AttachmentItem(id: "SKU-7890", kind: .product, name: "Sealant 500ml",    detail: "Stock: 64"),
        AttachmentItem(id: "SKU-2468", kind: .product, name: "Bracket Type-C",   detail: "Stock: 0"),
    ]
}
