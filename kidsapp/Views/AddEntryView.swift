import SwiftUI
import SwiftData

struct AddEntryView: View {
    let child: Child
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var type: EntryType = .meal
    @State private var timestamp = Date()
    @State private var note = ""
    
    // Conditional fields
    @State private var food = ""
    @State private var portion = "Full"
    @State private var startTime = Date()
    @State private var endTime = Date().addingTimeInterval(3600)
    @State private var sleepPosition: SleepPosition = .back
    @State private var nappyType = "Wet"
    @State private var moodState: MoodState = .happy
    @State private var drinkType: DrinkType = .water
    @State private var volumeML = 120
    
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    let portions = ["Full", "Half", "Small", "None"]
    let nappyTypes = ["Dry", "Wet", "Soiled", "Both"]
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Entry Type") {
                    Picker("Activity", selection: $type) {
                        ForEach(EntryType.allCases, id: \.self) { type in
                            Label(type.rawValue, systemImage: type.icon)
                                .tag(type)
                        }
                    }
                    .pickerStyle(.menu)
                    
                    DatePicker("Time", selection: $timestamp)
                }
                
                Section("Details") {
                    switch type {
                    case .meal:
                        TextField("Food", text: $food)
                        Picker("Portion", selection: $portion) {
                            ForEach(portions, id: \.self) { Text($0) }
                        }
                    case .sleep:
                        DatePicker("Start Time", selection: $startTime, displayedComponents: .hourAndMinute)
                        DatePicker("End Time", selection: $endTime, displayedComponents: .hourAndMinute)
                        Picker("Position", selection: $sleepPosition) {
                            ForEach(SleepPosition.allCases, id: \.self) { position in
                                Text(position.rawValue).tag(position)
                            }
                        }
                        if let sleepDurationText {
                            Text("Duration: \(sleepDurationText)")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    case .nappy:
                        Picker("Type", selection: $nappyType) {
                            ForEach(nappyTypes, id: \.self) { Text($0) }
                        }
                    case .mood:
                        Picker("Wellbeing", selection: $moodState) {
                            ForEach(MoodState.allCases, id: \.self) { state in
                                Text(state.rawValue).tag(state)
                            }
                        }
                    case .activity:
                        EmptyView()
                    case .fluid:
                        Picker("Drink Type", selection: $drinkType) {
                            ForEach(DrinkType.allCases, id: \.self) { drink in
                                Text(drink.rawValue).tag(drink)
                            }
                        }
                        Stepper("Volume: \(volumeML) ml", value: $volumeML, in: 30...500, step: 10)
                    }
                    
                    TextField("Notes (Optional)", text: $note, axis: .vertical)
                        .lineLimit(3...5)
                }
            }
            .navigationTitle("Add Entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveEntry()
                    }
                }
            }
            .alert("Wait!", isPresented: $showAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(alertMessage)
            }
            .onChange(of: type) { _, newType in
                clearInactiveFields(for: newType)
            }
        }
    }
    
    private func saveEntry() {
        // Validation logic
        if type == .meal && food.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            alertMessage = "Please enter what the child ate."
            showAlert = true
            return
        }
        
        if type == .sleep && endTime <= startTime {
            alertMessage = "Sleep end time must be after start time."
            showAlert = true
            return
        }
        
        if type == .fluid && volumeML <= 0 {
            alertMessage = "Please enter a valid fluid volume."
            showAlert = true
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
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            alertMessage = "Could not save entry: \(error.localizedDescription)"
            showAlert = true
        }
    }
    
    private var sleepDurationText: String? {
        guard endTime > startTime else { return nil }
        let components = Calendar.current.dateComponents([.hour, .minute], from: startTime, to: endTime)
        let hours = components.hour ?? 0
        let minutes = components.minute ?? 0
        return "\(hours)h \(minutes)m"
    }
    
    private func clearInactiveFields(for selectedType: EntryType) {
        if selectedType != .meal {
            food = ""
            portion = portions.first ?? "Full"
        }
        
        if selectedType != .sleep {
            startTime = Date()
            endTime = Date().addingTimeInterval(3600)
            sleepPosition = .back
        }
        
        if selectedType != .nappy {
            nappyType = nappyTypes.first ?? "Dry"
        }
        
        if selectedType != .mood {
            moodState = .happy
        }
        
        if selectedType != .fluid {
            drinkType = .water
            volumeML = 120
        }
    }
}
