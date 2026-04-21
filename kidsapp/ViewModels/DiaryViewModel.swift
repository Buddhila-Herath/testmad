import Foundation
import SwiftData
import SwiftUI

@Observable
class DiaryViewModel {
    var showOnlyToday: Bool = true
    var modelContext: ModelContext
    var child: Child
    
    init(modelContext: ModelContext, child: Child) {
        self.modelContext = modelContext
        self.child = child
    }
    
    var sortedEntries: [DiaryEntry] {
        let entries = child.diaryEntries.sorted { $0.timestamp > $1.timestamp }
        if showOnlyToday {
            return entries.filter { $0.timestamp.isToday }
        }
        return entries
    }
    
    var latestAttendance: AttendanceRecord? {
        child.attendanceRecords.sorted { $0.checkInTime > $1.checkInTime }.first
    }
    
    private var openAttendanceSessions: [AttendanceRecord] {
        child.attendanceRecords.filter { $0.checkOutTime == nil }
    }
    
    var isCheckedIn: Bool {
        latestAttendance?.checkOutTime == nil
    }
    
    var sortedIncidentReports: [IncidentReport] {
        child.incidents.sorted { $0.timestamp > $1.timestamp }
    }
    
    var sortedMilestones: [MilestoneEntry] {
        child.milestones.sorted { $0.date > $1.date }
    }
    
    func addEntry(type: EntryType, note: String, timestamp: Date, food: String? = nil, portion: String? = nil, startTime: Date? = nil, endTime: Date? = nil, sleepPosition: SleepPosition? = nil, moodState: MoodState? = nil, nappyType: String? = nil, drinkType: DrinkType? = nil, volumeML: Int? = nil) {
        guard validateEntryPayload(type: type, food: food, startTime: startTime, endTime: endTime, nappyType: nappyType, volumeML: volumeML) else {
            return
        }
        
        let newEntry = DiaryEntry(
            type: type,
            note: note,
            timestamp: timestamp,
            food: type == .meal ? food : nil,
            portion: type == .meal ? portion : nil,
            startTime: type == .sleep ? startTime : nil,
            endTime: type == .sleep ? endTime : nil,
            sleepPosition: type == .sleep ? sleepPosition : nil,
            moodState: type == .mood ? moodState : nil,
            nappyType: type == .nappy ? nappyType : nil,
            drinkType: type == .fluid ? drinkType : nil,
            volumeML: type == .fluid ? volumeML : nil
        )
        newEntry.child = child
        modelContext.insert(newEntry)
        try? modelContext.save()
    }
    
    func deleteEntry(_ entry: DiaryEntry) {
        modelContext.delete(entry)
        try? modelContext.save()
    }
    
    func checkIn(dropOffPerson: String, time: Date = Date()) -> String? {
        if !openAttendanceSessions.isEmpty {
            return "Child is already checked in."
        }
        
        let cleanedName = dropOffPerson.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleanedName.isEmpty {
            return "Please enter the drop-off person."
        }
        
        let record = AttendanceRecord(checkInTime: time, dropOffPerson: cleanedName)
        record.child = child
        modelContext.insert(record)
        try? modelContext.save()
        return nil
    }
    
    func checkOut(pickUpPerson: String, time: Date = Date()) -> String? {
        if openAttendanceSessions.count > 1 {
            return "Multiple open attendance sessions found. Please resolve records first."
        }
        
        guard let record = openAttendanceSessions.first else {
            return "No active check-in found."
        }
        
        let cleanedName = pickUpPerson.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleanedName.isEmpty {
            return "Please enter the pick-up person."
        }
        
        if time < record.checkInTime {
            return "Check-out time cannot be before check-in time."
        }
        
        record.pickUpPerson = cleanedName
        record.checkOutTime = time
        try? modelContext.save()
        return nil
    }
    
    func addIncidentReport(timestamp: Date, details: String, actionTaken: String, witnesses: String) -> String? {
        let cleanedDetails = details.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanedAction = actionTaken.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleanedDetails.isEmpty {
            return "Please enter an incident description."
        }
        if cleanedAction.isEmpty {
            return "Please enter the action taken."
        }
        
        let report = IncidentReport(timestamp: timestamp, details: cleanedDetails, actionTaken: cleanedAction, witnesses: witnesses.trimmingCharacters(in: .whitespacesAndNewlines))
        report.child = child
        modelContext.insert(report)
        try? modelContext.save()
        return nil
    }
    
    func addMilestone(area: MilestoneArea, observation: String, nextSteps: String, date: Date) -> String? {
        let cleanedObservation = observation.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanedNextSteps = nextSteps.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleanedObservation.isEmpty {
            return "Please add an observation."
        }
        if cleanedNextSteps.isEmpty {
            return "Please add next steps."
        }
        
        let milestone = MilestoneEntry(area: area, observation: cleanedObservation, nextSteps: cleanedNextSteps, date: date)
        milestone.child = child
        modelContext.insert(milestone)
        try? modelContext.save()
        return nil
    }
    
    private func validateEntryPayload(type: EntryType, food: String?, startTime: Date?, endTime: Date?, nappyType: String?, volumeML: Int?) -> Bool {
        switch type {
        case .meal:
            return !(food?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
        case .sleep:
            guard let startTime, let endTime else { return false }
            return endTime > startTime
        case .nappy:
            return !(nappyType?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
        case .fluid:
            return (volumeML ?? 0) > 0
        case .mood, .activity:
            return true
        }
    }
}
