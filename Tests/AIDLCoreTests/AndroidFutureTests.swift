import AIDLCore
@testable import AndroidFramework
import Binder
import Foundation
import Testing

/// `AndroidFuture`, as `AndroidFuture.writeToParcel` writes it.
@Suite struct AndroidFutureTests {

    private func roundTrip(_ future: AndroidFuture) throws -> AndroidFuture {
        var parcel = Parcel()
        try future.write(to: &parcel)
        var reader = parcel.reader()
        defer { #expect(reader.isAtEnd) }
        return try AndroidFuture(from: &reader)
    }

    @Test func completedValueMatchesJava() throws {
        var parcel = Parcel()
        try AndroidFuture(value: .string("done")).write(to: &parcel)
        var expected = Parcel()
        expected.append(Int32(1))  // done
        expected.append(Int32(0))  // not failed
        expected.append(Int32(0))  // VAL_STRING
        expected.append("done")
        #expect(parcel.bytes == expected.bytes)
        #expect(try roundTrip(AndroidFuture(value: .string("done"))).result == .success(.string("done")))
    }

    @Test func failureMatchesWriteThrowable() throws {
        let error = AndroidFuture.RemoteError(
            className: "java.lang.IllegalStateException", message: "bad", stackTrace: "\tat A.b(A.java:1)",
            cause: .init(className: "java.io.IOException", message: nil)
        )
        var parcel = Parcel()
        try AndroidFuture(error: error).write(to: &parcel)
        var expected = Parcel()
        expected.append(Int32(1))  // done
        expected.append(Int32(1))  // failed
        expected.append(Int32(1)); expected.append(Int32(0))  // has throwable, not a parcelable
        expected.append("java.lang.IllegalStateException")
        expected.append("bad")
        expected.append("\tat A.b(A.java:1)")
        expected.append(Int32(1)); expected.append(Int32(0))
        expected.append("java.io.IOException")
        expected.appendNullString()
        expected.append("")
        expected.append(Int32(0))  // no further cause
        #expect(parcel.bytes == expected.bytes)
        #expect(try roundTrip(AndroidFuture(error: error)).result == .failure(error))
    }

    @Test func rejectsParcelableException() throws {
        var parcel = Parcel()
        for word: Int32 in [1, 1, 1, 1] { parcel.append(word) }
        var reader = parcel.reader()
        #expect(throws: AndroidFutureError.parcelableException) { try AndroidFuture(from: &reader) }
    }

    @Test func pendingFutureReceivesItsOutcome() async throws {
        let (future, completion) = AndroidFuture.pending()
        var parcel = Parcel()
        try future.write(to: &parcel)
        #expect(parcel.objectOffsets.count == 1)
        var reader = parcel.reader()
        let received = try AndroidFuture(from: &reader)
        #expect(received.result == nil)
        #expect(completion.result == nil)

        try await received.complete(.long(42))
        #expect(try await completion.value == .long(42))
        // Later outcomes are ignored, as in Java.
        try await received.complete(.long(7))
        #expect(completion.result == .success(.long(42)))

        await #expect(throws: AndroidFutureError.notPending) { try await AndroidFuture(value: .null).complete(.null) }
    }

    @Test func waitersResumeWithFailure() async throws {
        let (future, completion) = AndroidFuture.pending()
        let error = AndroidFuture.RemoteError(className: "java.lang.SecurityException", message: "denied")
        let waiter = Task { try await completion.value }
        try await future.fail(error)
        await #expect(throws: error) { try await waiter.value }
    }

    @Test func parcelableValues() throws {
        let intent = Intent(action: "android.intent.action.VIEW")
        let value = try AndroidFramework.Bundle.Value(parcelable: intent)
        #expect(try value.parcelable(as: Intent.self) == intent)
        #expect(try value.parcelable(as: Rect.self) == nil)
        #expect(try AndroidFramework.Bundle.Value.int(1).parcelable(as: Intent.self) == nil)
        #expect(try roundTrip(AndroidFuture(value: value)).result == .success(value))
    }

    @Test func generatedBindingsUseFutures() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }
        func write(_ path: String, _ source: String) throws {
            let file = root.appendingPathComponent(path)
            try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try source.write(to: file, atomically: true, encoding: .utf8)
        }
        try write(
            "com/android/internal/infra/AndroidFuture.aidl",
            "package com.android.internal.infra;\n\nparcelable AndroidFuture<T>;\n"
        )
        try write("demo/IFutureService.aidl", """
            package demo;

            import com.android.internal.infra.AndroidFuture;

            oneway interface IFutureService {
                void getCount(in AndroidFuture<int> future);
                void lookup(String name, in AndroidFuture future);
            }

            """)
        let source = root.appendingPathComponent("demo/IFutureService.aidl").path
        let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("GeneratedFutureService.swift")
        #expect(try AIDLCompiler().compile(sourcePath: source, includePaths: [root.path], frameworkParcelables: true)
            == String(contentsOf: fixture, encoding: .utf8))

        let proxy = IFutureServiceProxy(remote: FutureService())
        let count = AndroidFuture.pending()
        try await proxy.getCount(count.future)
        #expect(try await count.completion.value == .int(3))

        let found = AndroidFuture.pending()
        try await proxy.lookup("missing", found.future)
        await #expect(throws: AndroidFuture.RemoteError(className: "java.util.NoSuchElementException", message: "missing")) {
            try await found.completion.value
        }
    }
}

private final class FutureService: IFutureServiceStub, @unchecked Sendable {

    override func getCount(_ future: AndroidFuture) async throws {
        try await future.complete(.int(3))
    }

    override func lookup(_ name: String, _ future: AndroidFuture) async throws {
        try await future.fail(.init(className: "java.util.NoSuchElementException", message: name))
    }
}
