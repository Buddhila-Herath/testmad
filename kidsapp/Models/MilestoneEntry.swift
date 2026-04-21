import Foundation
import SwiftData

enum MilestoneArea: String, Codable, CaseIterable {
    case communication = "Communication"
    case physicalDevelopment = "Physical Development"
    case personalSocialEmotional = "Personal, Social & Emotional"
    case literacy = "Literacy"
    case mathematics = "Mathematics"
    case expressiveArtsDesign = "Expressive Arts & Design"
    case understandingWorld = "Understanding the World"
}

@Model
final class MilestoneEntry: Identifiable {
    @Attribute(.unique) var id: UUID
    var area: MilestoneArea
    var observation: String
    var nextSteps: String
    var date: Date
    var child: Child?
    
    init(area: MilestoneArea, observation: String, nextSteps: String, date: Date = Date()) {
        self.id = UUID()
        self.area = area
        self.observation = observation
        self.nextSteps = nextSteps
        self.date = date
    }
}
