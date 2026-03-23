import Foundation
import SwiftUI

// MARK: - AppState

enum AppState {
    case idle
    case scanning
    case ready
    case cleaning
    case done(bytesFreed: Int64, skipped: [String])
    case error(String)
}

// MARK: - CleanerViewModel

/// Typealias kept for full source compatibility with existing views.
/// Implementation lives in AppScanStore.swift.
typealias CleanerViewModel = AppScanStore

// MARK: - AppState equatable helper

extension AppState: Equatable {
    static func == (lhs: AppState, rhs: AppState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle), (.scanning, .scanning), (.ready, .ready), (.cleaning, .cleaning): return true
        case (.done(let a, _), .done(let b, _)): return a == b
        case (.error(let a), .error(let b)): return a == b
        default: return false
        }
    }
}
