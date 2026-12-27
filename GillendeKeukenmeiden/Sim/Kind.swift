import Foundation

/// Het assortiment op het schap.
enum Kind: String, CaseIterable, Identifiable {
    case meid, bep, koor, klapper, pijl, bloem
    var id: String { rawValue }

    var naam: String {
        switch self {
        case .meid: "Keukenmeid"
        case .bep: "Dikke Bep"
        case .koor: "Meidenkoor"
        case .klapper: "Klapperrol"
        case .pijl: "Vuurpijl"
        case .bloem: "Grondbloem"
        }
    }
    /// Meiden vliegen gillend rond; de rest heeft eigen gedrag.
    var gilt: Bool { self == .meid || self == .bep || self == .koor }
}
