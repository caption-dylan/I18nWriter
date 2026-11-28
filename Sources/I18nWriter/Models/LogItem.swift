import SwiftUI

struct LogItem: Identifiable, Hashable {
    let id = UUID()
    let message: String
    let color: Color
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
