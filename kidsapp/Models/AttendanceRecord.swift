import Foundation
import SwiftData

@Model
final class AttendanceRecord: Identifiable {
    @Attribute(.unique) var id: UUID
    var checkInTime: Date
    var checkOutTime: Date?
    var dropOffPerson: String
    var pickUpPerson: String?
    var child: Child?
    
    init(checkInTime: Date = Date(), checkOutTime: Date? = nil, dropOffPerson: String, pickUpPerson: String? = nil) {
        self.id = UUID()
        self.checkInTime = checkInTime
        self.checkOutTime = checkOutTime
        self.dropOffPerson = dropOffPerson
        self.pickUpPerson = pickUpPerson
    }
}
