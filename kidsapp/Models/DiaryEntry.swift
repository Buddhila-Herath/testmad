import Foundation
import SwiftData

enum EntryType: String, Codable, CaseIterable {
    case meal = "Meal"
    case sleep = "Sleep"
    case nappy = "Nappy"
    case mood = "Mood"
    case activity = "Activity"
    case fluid = "Fluid Intake"
    
    var icon: String {
        switch self {
        case .meal: return "fork.knife"
        case .sleep: return "bed.double.fill"
        case .nappy: return "toilet.fill"
        case .mood: return "face.smiling.fill"
        case .activity: return "figure.run"
        case .fluid: return "drop.fill"
        }
    }
}

enum SleepPosition: String, Codable, CaseIterable {
    case back = "Back"
    case side = "Side"
    case front = "Front"
}

enum MoodState: String, Codable, CaseIterable {
    case happy = "😊 Happy"
    case unsettled = "😐 Unsettled"
    case poorly = "😢 Poorly"
}

enum DrinkType: String, Codable, CaseIterable {
    case water = "Water"
    case milk = "Milk"
    case juice = "Juice"
    case formula = "Formula"
    case other = "Other"
}

@Model
final class DiaryEntry: Identifiable {
    @Attribute(.unique) var id: UUID
    var type: EntryType
    var timestamp: Date
    var note: String
    
    // Meal details
    var food: String?
    var portion: String?
    
    // Sleep details
    var startTime: Date?
    var endTime: Date?
    var sleepPosition: SleepPosition?
    
    // Mood details
    var moodState: MoodState?
    
    // Nappy details
    var nappyType: String? // Dry, Wet, Soiled
    
    // Fluid details
    var drinkType: DrinkType?
    var volumeML: Int?
    
    var child: Child?
    
    init(type: EntryType, note: String = "", timestamp: Date = Date(), food: String? = nil, portion: String? = nil, startTime: Date? = nil, endTime: Date? = nil, sleepPosition: SleepPosition? = nil, moodState: MoodState? = nil, nappyType: String? = nil, drinkType: DrinkType? = nil, volumeML: Int? = nil) {
        self.id = UUID()
        self.type = type
        self.note = note
        self.timestamp = timestamp
        self.food = food
        self.portion = portion
        self.startTime = startTime
        self.endTime = endTime
        self.sleepPosition = sleepPosition
        self.moodState = moodState
        self.nappyType = nappyType
        self.drinkType = drinkType
        self.volumeML = volumeML
    }
}
