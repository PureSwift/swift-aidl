import AIDLCore
@testable import AndroidFramework
import Binder
import Foundation
import Testing

/// Parcelables, unions and enums declared inside a parcelable or union, which
/// generate as nested Swift types.
@Suite struct NestedDeclarationTests {

    private static let gestureAIDL = """
        package demo;
        parcelable Gesture {
            Trigger trigger;
            Kind kind = Kind.KEY;
            KeyTrigger[] history;
            @nullable Trigger.Detail detail;
            parcelable KeyTrigger {
                int keycode;
                int modifiers;
            }
            @Backing(type="int")
            enum Kind {
                KEY = 1,
                TOUCH = 2,
            }
            union Trigger {
                KeyTrigger key;
                int touchpadGesture;
                parcelable Detail {
                    String note;
                }
            }
        }

        """

    private static let serviceAIDL = """
        package demo;
        import demo.Gesture;
        interface IGestureService {
            Gesture echo(in Gesture gesture);
            Gesture.Trigger first(in Gesture.KeyTrigger[] keys);
        }

        """

    /// Write `sources`, keyed by file name, to a new `demo` package.
    private static func package(_ sources: [String: String]) throws -> URL {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let package = root.appendingPathComponent("demo", isDirectory: true)
        try FileManager.default.createDirectory(at: package, withIntermediateDirectories: true)
        for (name, source) in sources {
            try source.write(to: package.appendingPathComponent(name), atomically: true, encoding: .utf8)
        }
        return root
    }

    @Test func generatesNestedTypes() throws {
        let root = try Self.package(["Gesture.aidl": Self.gestureAIDL, "IGestureService.aidl": Self.serviceAIDL])
        defer { try? FileManager.default.removeItem(at: root) }
        let fixtures = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        for (source, fixture) in [
            ("Gesture.aidl", "GeneratedGesture.swift"),
            ("IGestureService.aidl", "GeneratedGestureService.swift"),
        ] {
            let emitted = try AIDLCompiler().compile(
                sourcePath: root.appendingPathComponent("demo/\(source)").path, includePaths: [root.path]
            )
            #expect(emitted == (try String(contentsOf: fixtures.appendingPathComponent(fixture), encoding: .utf8)))
        }
    }

    @Test func nestedTypesMatchTheAIDLLayout() throws {
        let gesture = Gesture(
            trigger: .key(Gesture.KeyTrigger(keycode: 30, modifiers: 1)),
            kind: .TOUCH,
            history: [Gesture.KeyTrigger(keycode: 5, modifiers: 0)],
            detail: Gesture.Trigger.Detail(note: "n")
        )
        var detail = Parcel()
        detail.append("n")
        var payload = Parcel()
        payload.append(Int32(1)); payload.append(Int32(0))  // trigger present, `key` variant
        payload.append(Int32(1)); payload.append(Int32(12)); payload.append(Int32(30)); payload.append(Int32(1))
        payload.append(Int32(2))  // kind
        payload.append(Int32(1))  // one history entry
        payload.append(Int32(1)); payload.append(Int32(12)); payload.append(Int32(5)); payload.append(Int32(0))
        payload.append(Int32(1)); payload.append(Int32(detail.bytes.count + 4)); payload.appendRaw(detail.bytes)
        var expected = Parcel()
        expected.append(Int32(payload.bytes.count + 4))
        expected.appendRaw(payload.bytes)

        var parcel = Parcel()
        try gesture.write(to: &parcel)
        #expect(parcel.bytes == expected.bytes)
        var reader = parcel.reader()
        let read = try Gesture(from: &reader)
        #expect(reader.isAtEnd)
        guard case let .key(key) = read.trigger else {
            Issue.record("expected the key trigger")
            return
        }
        #expect(key.keycode == 30)
        #expect(read.kind == .TOUCH)
        #expect(read.history.map(\.keycode) == [5])
        #expect(read.detail?.note == "n")
    }

    @Test func methodsUseNestedTypes() async throws {
        let proxy = IGestureServiceProxy(remote: GestureService())
        let echoed = try await proxy.echo(Gesture(trigger: .touchpadGesture(3)))
        guard case .touchpadGesture(3) = echoed.trigger else {
            Issue.record("expected the touchpad trigger")
            return
        }
        guard case let .key(key) = try await proxy.first([Gesture.KeyTrigger(keycode: 7, modifiers: 2)]) else {
            Issue.record("expected the key trigger")
            return
        }
        #expect(key.keycode == 7)
    }

    @Test func rejectsANestedInterface() throws {
        let root = try Self.package(["Outer.aidl": """
            package demo;
            parcelable Outer {
                int value;
                interface IInner {
                    void ping();
                }
            }
            """])
        defer { try? FileManager.default.removeItem(at: root) }
        #expect(throws: AIDLSwiftGenerationError.self) {
            try AIDLCompiler().compile(sourcePath: root.appendingPathComponent("demo/Outer.aidl").path, includePaths: [root.path])
        }
    }

    @Test func rejectsATopLevelTypeANestedOneHides() throws {
        let root = try Self.package([
            "Point.aidl": "package demo;\nparcelable Point { int x; }\n",
            "Outer.aidl": """
                package demo;
                import demo.Point;
                parcelable Outer {
                    demo.Point point;
                    parcelable Point {
                        int y;
                    }
                }
                """,
        ])
        defer { try? FileManager.default.removeItem(at: root) }
        #expect(throws: AIDLSwiftGenerationError.self) {
            try AIDLCompiler().compile(sourcePath: root.appendingPathComponent("demo/Outer.aidl").path, includePaths: [root.path])
        }
    }
}

private final class GestureService: IGestureServiceStub, @unchecked Sendable {
    override func echo(_ gesture: Gesture) async throws -> Gesture { gesture }

    override func first(_ keys: [Gesture.KeyTrigger]) async throws -> Gesture.Trigger {
        .key(keys.first ?? Gesture.KeyTrigger())
    }
}
