import SwiftUI
import SwiftData

struct ChildDiaryView: View {
    let child: Child
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: DiaryViewModel?
    @State private var showAddEntry = false
    @State private var showEmergencyAlert = false
    @State private var showIncidentSheet = false
    @State private var showMilestoneSheet = false
    @State private var dropOffPerson = ""
    @State private var pickUpPerson = ""
    @State private var showAttendanceAlert = false
    @State private var attendanceAlertMessage = ""
    @State private var showAllIncidents = false
    @State private var showAllMilestones = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Child Info Header
            HStack {
                Text(child.avatar)
                    .font(.largeTitle)
                VStack(alignment: .leading) {
                    Text(child.name)
                        .font(.title2.bold())
                    Text("\(child.age) years old")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Button {
                    showEmergencyAlert = true
                } label: {
                    Image(systemName: "phone.circle.fill")
                        .font(.largeTitle)
                        .foregroundColor(.red)
                }
            }
            .padding()
            .background(Color(.systemBackground))
            .shadow(color: .black.opacity(0.05), radius: 5, y: 5)
            
            // Allergy Banner
            if !child.allergies.isEmpty {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                    Text("Allergies: \(child.allergies.joined(separator: ", "))")
                        .font(.caption.bold())
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.vertical, 8)
                .background(Color.red.opacity(0.1))
                .foregroundColor(.red)
            }
            
            // Timeline
            List {
                Section("Diary Filter") {
                    Toggle("Show Today Only", isOn: Binding(
                        get: { viewModel?.showOnlyToday ?? true },
                        set: { viewModel?.showOnlyToday = $0 }
                    ))
                    .font(.subheadline)
                }
                
                Section("Timeline") {
                    if let sortedEntries = viewModel?.sortedEntries, !sortedEntries.isEmpty {
                        ForEach(sortedEntries) { entry in
                            DiaryEntryRow(entry: entry)
                                .swipeActions {
                                    Button(role: .destructive) {
                                        viewModel?.deleteEntry(entry)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                        }
                    } else {
                        ContentUnavailableView(
                            "No Records",
                            systemImage: "calendar.badge.exclamationmark",
                            description: Text("No entries found for this period.")
                        )
                    }
                }

                Section("Attendance") {
                    HStack {
                        Text("Current Status")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text((viewModel?.isCheckedIn ?? false) ? "Checked In" : "Checked Out")
                            .foregroundColor((viewModel?.isCheckedIn ?? false) ? .green : .secondary)
                            .fontWeight(.semibold)
                    }
                    
                    if let latestAttendance = viewModel?.latestAttendance {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Last Session")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text("In: \(latestAttendance.checkInTime.formattedDate) \(latestAttendance.checkInTime.formattedTime)")
                                .font(.subheadline)
                            
                            if let checkOut = latestAttendance.checkOutTime {
                                Text("Out: \(checkOut.formattedDate) \(checkOut.formattedTime)")
                                    .font(.subheadline)
                            }
                        }
                        .foregroundColor(.secondary)
                    }
                    
                    if viewModel?.isCheckedIn ?? false {
                        TextField("Pick-up person", text: $pickUpPerson)
                        Button {
                            if let error = viewModel?.checkOut(pickUpPerson: pickUpPerson) {
                                attendanceAlertMessage = error
                                showAttendanceAlert = true
                                return
                            }
                            pickUpPerson = ""
                        } label: {
                            Label("Check Out Now", systemImage: "arrow.right.circle.fill")
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.orange)
                    } else {
                        TextField("Drop-off person", text: $dropOffPerson)
                        Button {
                            if let error = viewModel?.checkIn(dropOffPerson: dropOffPerson) {
                                attendanceAlertMessage = error
                                showAttendanceAlert = true
                                return
                            }
                            dropOffPerson = ""
                        } label: {
                            Label("Check In Now", systemImage: "checkmark.circle.fill")
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.green)
                    }
                }
                
                Section("Keyworker Actions") {
                    Button {
                        showIncidentSheet = true
                    } label: {
                        Label("Add Incident Report", systemImage: "exclamationmark.bubble.fill")
                    }
                    
                    Button {
                        showMilestoneSheet = true
                    } label: {
                        Label("Add Milestone Entry", systemImage: "flag.fill")
                    }
                }
                
                Section("Incident Reports") {
                    if let reports = viewModel?.sortedIncidentReports, !reports.isEmpty {
                        ForEach(showAllIncidents ? reports : Array(reports.prefix(2))) { report in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(report.timestamp.formattedDate)
                                    .font(.headline)
                                Text(report.details)
                                    .font(.subheadline)
                                    .lineLimit(2)
                                Text("Action: \(report.actionTaken)")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .lineLimit(2)
                                if !report.witnesses.isEmpty {
                                    Text("Witnesses: \(report.witnesses)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .lineLimit(1)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                        if reports.count > 2 {
                            Button(showAllIncidents ? "Show Less" : "View All (\(reports.count))") {
                                showAllIncidents.toggle()
                            }
                        }
                    } else {
                        Text("No incident reports yet.")
                            .foregroundColor(.secondary)
                    }
                }
                
                Section("Milestones") {
                    if let milestones = viewModel?.sortedMilestones, !milestones.isEmpty {
                        ForEach(showAllMilestones ? milestones : Array(milestones.prefix(2))) { milestone in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(milestone.area.rawValue)
                                    .font(.headline)
                                Text(milestone.observation)
                                    .font(.subheadline)
                                    .lineLimit(2)
                                Text("Next: \(milestone.nextSteps)")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .lineLimit(2)
                                Text(milestone.date.formattedDate)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.vertical, 4)
                        }
                        if milestones.count > 2 {
                            Button(showAllMilestones ? "Show Less" : "View All (\(milestones.count))") {
                                showAllMilestones.toggle()
                            }
                        }
                    } else {
                        Text("No milestones recorded yet.")
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .navigationTitle("Diary")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAddEntry = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                }
            }
        }
        .sheet(isPresented: $showAddEntry) {
            AddEntryView(child: child)
        }
        .sheet(isPresented: $showIncidentSheet) {
            AddIncidentReportSheet { timestamp, details, actionTaken, witnesses in
                if let error = viewModel?.addIncidentReport(timestamp: timestamp, details: details, actionTaken: actionTaken, witnesses: witnesses) {
                    attendanceAlertMessage = error
                    showAttendanceAlert = true
                    return false
                }
                return true
            }
        }
        .sheet(isPresented: $showMilestoneSheet) {
            AddMilestoneSheet { area, observation, nextSteps, date in
                if let error = viewModel?.addMilestone(area: area, observation: observation, nextSteps: nextSteps, date: date) {
                    attendanceAlertMessage = error
                    showAttendanceAlert = true
                    return false
                }
                return true
            }
        }
        .alert("Emergency Contact", isPresented: $showEmergencyAlert) {
            Button("Call \(child.emergencyContact.components(separatedBy: ":").first ?? "Contact")", role: .none) { }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text(child.emergencyContact)
        }
        .alert("Validation", isPresented: $showAttendanceAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(attendanceAlertMessage)
        }
        .onAppear {
            if viewModel == nil {
                viewModel = DiaryViewModel(modelContext: modelContext, child: child)
            }
        }
    }
}

private struct AddIncidentReportSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var timestamp = Date()
    @State private var details = ""
    @State private var actionTaken = ""
    @State private var witnesses = ""
    
    let onSave: (Date, String, String, String) -> Bool
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Incident") {
                    DatePicker("Date & Time", selection: $timestamp)
                    TextField("Description", text: $details, axis: .vertical)
                        .lineLimit(2...5)
                    TextField("Action Taken", text: $actionTaken, axis: .vertical)
                        .lineLimit(2...5)
                    TextField("Witnesses", text: $witnesses)
                }
            }
            .navigationTitle("Incident Report")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if onSave(timestamp, details, actionTaken, witnesses) {
                            dismiss()
                        }
                    }
                }
            }
        }
    }
}

private struct AddMilestoneSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var area: MilestoneArea = .communication
    @State private var observation = ""
    @State private var nextSteps = ""
    @State private var date = Date()
    
    let onSave: (MilestoneArea, String, String, Date) -> Bool
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Milestone") {
                    Picker("Area", selection: $area) {
                        ForEach(MilestoneArea.allCases, id: \.self) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    TextField("Observation", text: $observation, axis: .vertical)
                        .lineLimit(2...5)
                    TextField("Next Steps", text: $nextSteps, axis: .vertical)
                        .lineLimit(2...5)
                }
            }
            .navigationTitle("Add Milestone")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if onSave(area, observation, nextSteps, date) {
                            dismiss()
                        }
                    }
                }
            }
        }
    }
}
