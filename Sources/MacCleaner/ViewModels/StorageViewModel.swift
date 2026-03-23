import Foundation
import SwiftUI

// MARK: - StorageCategory
// Data model used by both AppScanStore and StorageView.
// Scanning logic has been moved to AppScanStore.swift.

struct StorageCategory: Identifiable {
    let id: LKey
    let icon: String
    let color: Color
    var bytes: Int64
    var isCalculating: Bool = false
    var fraction: Double = 0
    var paths: [String] = []
}
