import AIDLCore
import AndroidFramework
import Binder
import CBinder
import Foundation
import Synchronization
import Testing

/// Framework parcelables that carry binders, plus `Rect`, against what their
/// Java `writeToParcel` writes.
@Suite struct BinderFrameworkParcelableTests {

    @Test func rectIsFourInts() throws {
        let rect = Rect(left: 1, top: 2, right: 11, bottom: 22)
        var parcel = Parcel()
        try rect.write(to: &parcel)
        var expected = Parcel()
        for value: Int32 in [1, 2, 11, 22] { expected.append(value) }
        #expect(parcel.bytes == expected.bytes)
        var reader = parcel.reader()
        #expect(try Rect(from: &reader) == rect)
        #expect(rect.width == 10 && rect.height == 20)
    }

    @Test func pendingIntentIsItsTarget() throws {
        let target = BinderStub(descriptor: "android.content.IIntentSender")
        var parcel = Parcel()
        try PendingIntent(target: target).write(to: &parcel)
        var expected = Parcel()
        expected.appendStrongBinder(target)
        #expect(parcel == expected)
        var reader = parcel.reader()
        #expect(try PendingIntent(from: &reader).target === target)

        // Java reads a null target as a null PendingIntent.
        var null = Parcel()
        null.appendStrongBinder(nil)
        reader = null.reader()
        #expect(throws: ParcelError.self) { try PendingIntent(from: &reader) }
    }

    @Test func imeTrackerTokenIsBinderThenString8() throws {
        let binder = BinderStub(descriptor: "android.os.IBinder")
        var parcel = Parcel()
        try ImeTracker.Token(binder: binder, tag: "ime").write(to: &parcel)
        let objectSize = MemoryLayout<flat_binder_object>.size + 4
        #expect(parcel.objectOffsets == [0])
        #expect(Array(parcel.bytes[objectSize...]) == [3, 0, 0, 0, 0x69, 0x6D, 0x65, 0])
        var reader = parcel.reader()
        let token = try ImeTracker.Token(from: &reader)
        #expect(token == ImeTracker.Token(binder: binder, tag: "ime"))
        #expect(reader.isAtEnd)
    }

    @Test func remoteCallbackDeliversResults() async throws {
        let received = Mutex<[AndroidFramework.Bundle?]>([])
        let callback = RemoteCallback { result in received.withLock { $0.append(result) } }

        // It travels as its binder, and reads back as the same object.
        var parcel = Parcel()
        try callback.write(to: &parcel)
        var reader = parcel.reader()
        let arrived = try RemoteCallback(from: &reader)
        #expect(arrived == callback)

        try await arrived.sendResult(AndroidFramework.Bundle(["ok": .bool(true)]))
        try await arrived.sendResult(nil)
        #expect(received.withLock { $0 } == [AndroidFramework.Bundle(["ok": .bool(true)]), nil])
    }

    @Test func remoteCallbackSendsTheJavaRequest() async throws {
        let request = Mutex<Parcel?>(nil)
        let flags = Mutex<TransactionFlags>([])
        let recorder = Recorder { data, sent in
            request.withLock { $0 = data }
            flags.withLock { $0 = sent }
        }
        try await RemoteCallback(binder: recorder).sendResult(AndroidFramework.Bundle())

        var expected = Parcel()
        expected.appendInterfaceToken("android.os.IRemoteCallback")
        expected.append(Int32(1))  // present
        expected.append(Int32(0))  // empty bundle
        #expect(request.withLock { $0 } == expected)
        #expect(flags.withLock { $0 }.contains(.oneWay))
    }

    @Test func generatedBindingsNameNestedTypes() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }
        for (path, source) in [
            ("android/view/inputmethod/ImeTracker.aidl", "package android.view.inputmethod; parcelable ImeTracker.Token;"),
            ("android/os/RemoteCallback.aidl", "package android.os; parcelable RemoteCallback;"),
            ("android/graphics/Rect.aidl", "package android.graphics; parcelable Rect;"),
            ("android/view/InsetsSourceControl.aidl", """
                package android.view;
                parcelable InsetsSourceControl;
                parcelable InsetsSourceControl.Array;
                """),
            ("demo/IInsets.aidl", """
                package demo;
                import android.graphics.Rect;
                import android.os.RemoteCallback;
                import android.view.InsetsSourceControl;
                import android.view.inputmethod.ImeTracker;
                interface IInsets {
                    void showInsets(int types, in @nullable ImeTracker.Token statsToken);
                    Rect frame();
                    void requestFrame(in RemoteCallback callback);
                    InsetsSourceControl.Array controls(in InsetsSourceControl.Array controls);
                    boolean stableInsets(out Rect insets, inout Rect bounds);
                }

                """),
        ] {
            let file = root.appendingPathComponent(path)
            try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try source.write(to: file, atomically: true, encoding: .utf8)
        }
        let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("GeneratedInsets.swift")
        #expect(try AIDLCompiler().compile(
            sourcePath: root.appendingPathComponent("demo/IInsets.aidl").path,
            includePaths: [root.path], frameworkParcelables: true
        ) == String(contentsOf: fixture, encoding: .utf8))
    }

    @Test func generatedNestedTypeRoundTrips() async throws {
        let service = InsetsService()
        let proxy = IInsetsProxy(remote: service)
        let token = ImeTracker.Token(binder: BinderStub(descriptor: "android.os.IBinder"), tag: "show")
        try await proxy.showInsets(1, token)
        try await proxy.showInsets(2, nil)
        #expect(service.tokens.withLock { $0 } == [token, nil])
        #expect(try await proxy.frame() == Rect(right: 100, bottom: 50))
        // A nested type may have the name of a Swift one.
        let controls = InsetsSourceControl.Array([InsetsSourceControl(id: 3, type: 8, leash: nil)])
        #expect(try await proxy.controls(controls) == controls)
        var insets: Rect?, bounds = Rect(right: 10, bottom: 20)
        #expect(try await proxy.stableInsets(&insets, &bounds))
        #expect(insets == Rect(top: 5))
        #expect(bounds == Rect(top: 5, right: 10, bottom: 20))
    }
}

/// An `IBinder` that records what is sent to it.
private final class Recorder: IBinder {
    let record: @Sendable (Parcel, TransactionFlags) -> Void

    init(_ record: @escaping @Sendable (Parcel, TransactionFlags) -> Void) {
        self.record = record
    }

    func transact(code: UInt32, data: Parcel, flags: TransactionFlags) async throws -> Parcel {
        record(data, flags)
        return Parcel()
    }
}

private final class InsetsService: IInsetsStub, @unchecked Sendable {
    let tokens = Mutex<[ImeTracker.Token?]>([])

    override func showInsets(_ types: Int32, _ token: ImeTracker.Token?) async throws {
        tokens.withLock { $0.append(token) }
    }

    override func frame() async throws -> Rect {
        Rect(right: 100, bottom: 50)
    }

    override func controls(_ controls: InsetsSourceControl.Array) async throws -> InsetsSourceControl.Array {
        controls
    }

    override func stableInsets(_ insets: inout Rect?, _ bounds: inout Rect) async throws -> Bool {
        insets = Rect(top: 5)
        bounds.top += 5
        return true
    }
}
