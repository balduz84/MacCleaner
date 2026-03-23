import SwiftUI

// MARK: - APFSVolume

struct APFSVolume: Identifiable {
    let id = UUID()
    let diskID: String          // e.g. "disk3s1"
    let role: Role
    let bytes: Int64

    var sizeFormatted: String {
        ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
    }

    // MARK: - Role

    enum Role: String {
        case data       = "Data"
        case system     = "System"
        case vm         = "VM"
        case preboot    = "Preboot"
        case recovery   = "Recovery"
        case unknown    = "Unknown"

        var displayName: String {
            switch self {
            case .data:     return "Data"
            case .system:   return "System (macOS)"
            case .vm:       return "VM / Swap"
            case .preboot:  return "Preboot"
            case .recovery: return "Recovery"
            case .unknown:  return "Other Volume"
            }
        }

        var description: String {
            switch self {
            case .data:
                return "All user files, apps, documents and your home folder."
            case .system:
                return "The sealed, read-only macOS system. Managed exclusively by Apple software updates — cannot be modified."
            case .vm:
                return "Virtual memory / swap. macOS writes RAM overflow here. Size fluctuates with RAM pressure; managed automatically by the kernel."
            case .preboot:
                return "Boot data, EFI firmware helpers and kernel caches needed to start macOS."
            case .recovery:
                return "The macOS Recovery partition used for reinstallation and first-aid."
            case .unknown:
                return "A secondary APFS volume (e.g. a virtual machine disk image or an external container)."
            }
        }

        var isCleanable: Bool {
            switch self {
            case .data:    return true
            case .vm:      return false   // managed by kernel
            case .system:  return false
            case .preboot: return false
            case .recovery:return false
            case .unknown: return false
            }
        }

        var icon: String {
            switch self {
            case .data:     return "folder.fill"
            case .system:   return "lock.shield.fill"
            case .vm:       return "memorychip"
            case .preboot:  return "bolt.fill"
            case .recovery: return "lifepreserver"
            case .unknown:  return "externaldrive.fill"
            }
        }

        var color: Color {
            switch self {
            case .data:     return .blue
            case .system:   return Color(red: 0.55, green: 0.55, blue: 0.6)
            case .vm:       return .orange
            case .preboot:  return .yellow
            case .recovery: return .green
            case .unknown:  return .purple
            }
        }
    }
}
