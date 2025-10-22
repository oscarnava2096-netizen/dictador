import Foundation
import CoreData

extension Report {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Report> {
        return NSFetchRequest<Report>(entityName: "Report")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var createdAt: Date?
    @NSManaged public var technique: String?
    @NSManaged public var findings: String?
    @NSManaged public var impression: String?

}

extension Report : Identifiable {

}
