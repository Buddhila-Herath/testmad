import Foundation
import SwiftData

@Model
final class IncidentReport: Identifiable {
    @Attribute(.unique) var id: UUID
    var timestamp: Date
    var details: String
    var actionTaken: String
    var witnesses: String
    var child: Child?
    
    init(timestamp: Date = Date(), details: String, actionTaken: String, witnesses: String = "") {
        self.id = UUID()
        self.timestamp = timestamp
        self.details = details
        self.actionTaken = actionTaken
        self.witnesses = witnesses
    }
}
