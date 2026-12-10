@testable import AndroidFramework
import Binder
import Synchronization
import Testing

/// `ResultReceiver` and `PrintJobInfo`, as their Java `writeToParcel` writes
/// them.
@Suite struct PrintAndResultTests {

    @Test func resultReceiverDeliversResults() async throws {
        let received = Mutex<[(Int32, AndroidFramework.Bundle?)]>([])
        let receiver = ResultReceiver { code, data in received.withLock { $0.append((code, data)) } }
        var parcel = Parcel()
        try receiver.write(to: &parcel)
        #expect(parcel.objectOffsets.count == 1)
        var reader = parcel.reader()
        let remote = try ResultReceiver(from: &reader)
        #expect(remote == receiver)

        try await remote.send(-1, AndroidFramework.Bundle(["ok": .bool(true)]))
        try await remote.send(0, nil)
        let results = received.withLock { $0 }
        #expect(results.map(\.0) == [-1, 0])
        #expect(results[0].1 == AndroidFramework.Bundle(["ok": .bool(true)]))
        #expect(results[1].1 == nil)
    }

    @Test func printJobInfoMatchesJava() throws {
        var job = PrintJobInfo(id: PrintJobId("job-1"), label: "Report")
        job.state = 2
        job.copies = 1
        job.pageRanges = [PageRange.allPages]
        job.documentInfo = PrintDocumentInfo(name: "report.pdf", pageCount: 3, dataSize: 4096)
        job.status = "Queued"

        var parcel = Parcel()
        try job.write(to: &parcel)
        var expected = Parcel()
        expected.append("android.print.PrintJobId")
        try PrintJobId("job-1").write(to: &expected)
        expected.append("Report")
        expected.appendNullString()  // no printer ID
        expected.appendNullString()  // no printer name
        expected.append(Int32(2))  // state
        expected.append(Int32(0))  // appId
        expected.appendNullString()  // tag
        expected.append(Int64(0))  // creationTime
        expected.append(Int32(1))  // copies
        expected.append(Int32(1))  // one page range
        expected.append("android.print.PageRange")
        expected.append(Int32(0)); expected.append(Int32.max)
        expected.appendNullString()  // no attributes
        expected.append("android.print.PrintDocumentInfo")
        expected.append("report.pdf"); expected.append(Int32(3)); expected.append(Int32(0)); expected.append(Int64(4096))
        expected.append(bitPattern: Float(-1).bitPattern)  // progress
        expected.append(Int32(1)); expected.appendString8("Queued")  // status
        expected.append(Int32(0))  // statusRes
        expected.append(Int32(1)); expected.appendString8(nil)  // statusResAppPackageName
        expected.append(Int32(0))  // canceling
        expected.append(Int32(-1))  // no advanced options
        #expect(parcel.bytes == expected.bytes)

        var reader = parcel.reader()
        #expect(try PrintJobInfo(from: &reader) == job)
        #expect(reader.isAtEnd)
    }

    @Test func printAttributesRoundTrip() throws {
        var attributes = PrintAttributes()
        attributes.mediaSize = .init(id: "ISO_A4", label: "A4", widthMils: 8268, heightMils: 11693)
        attributes.resolution = .init(id: "300", label: "300 dpi", horizontalDpi: 300, verticalDpi: 300)
        attributes.minMargins = .init(leftMils: 0, topMils: 0, rightMils: 0, bottomMils: 0)
        attributes.colorMode = 2
        attributes.duplexMode = 2
        var job = PrintJobInfo()
        job.attributes = attributes
        job.printerId = PrinterId(serviceName: ComponentName(packageName: "com.example", className: "com.example.Print"), localID: "p1")
        job.advancedOptions = AndroidFramework.Bundle(["tray": .int(2)])
        var parcel = Parcel()
        try job.write(to: &parcel)
        var reader = parcel.reader()
        #expect(try PrintJobInfo(from: &reader) == job)
    }

    @Test func rejectsAnotherParcelableClass() throws {
        var parcel = Parcel()
        parcel.append("android.print.Other")
        var reader = parcel.reader()
        #expect(throws: ParcelableClassError(expected: "android.print.PrintJobId", actual: "android.print.Other")) {
            try PrintJobInfo(from: &reader)
        }
    }
}
