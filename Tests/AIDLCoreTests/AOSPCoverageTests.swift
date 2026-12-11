@testable import AIDLCore
import Foundation
import Testing

private let coverageReportPath = ProcessInfo.processInfo.environment["AIDL_COVERAGE_REPORT"]

@Test(
    "Report Swift generation coverage for AOSP interfaces",
    .enabled(if: ProcessInfo.processInfo.environment["AIDL_COVERAGE"] != nil,
             "Set AIDL_COVERAGE=1 to report generation coverage for the AOSP corpus.")
)
func reportsAOSPGenerationCoverage() throws {
    try #require(FileManager.default.fileExists(atPath: corpusRoot.path), "Run Scripts/fetch-aosp-aidl.sh first.")
    var coverage = GenerationCoverage()
    for project in [
        "frameworks/base",
        "frameworks/libs/modules-utils",
        "packages/modules/Wifi",
        "packages/modules/Bluetooth",
    ] {
        for file in try aidlFiles(in: corpusRoot.appendingPathComponent(project, isDirectory: true)) {
            try coverage.measure(file)
        }
    }
    #expect(coverage.interfaces > 0, "No AIDL interfaces found. Run Scripts/fetch-aosp-aidl.sh.")
    let report = coverage.report()
    print(report, terminator: "")
    if let coverageReportPath {
        try report.write(toFile: coverageReportPath, atomically: true, encoding: .utf8)
    }
}

private struct GenerationCoverage {
    var interfaces = 0
    var analyzedInterfaces = 0
    var generatedInterfaces = 0
    var methods = 0
    var analyzedMethods = 0
    var generatedMethods = 0
    var analysisFailures: [String: Int] = [:]
    var interfaceBlockers: [String: Int] = [:]
    var methodBlockers: [String: Int] = [:]
    var blockingTypes: [String: Int] = [:]

    mutating func measure(_ file: URL) throws {
        var parser = try AIDLParser(source: String(contentsOf: file, encoding: .utf8), sourcePath: file.path)
        guard case let .interface(interface)? = try parser.parse().declarations.first else { return }
        interfaces += 1
        methods += interface.methods.count

        let graph: AIDLSourceGraph
        let resolver: AIDLTypeResolver
        do {
            graph = try AIDLCompiler().analyze(
                sourcePath: file.path, includePaths: includePaths, preprocessedPaths: [frameworkAIDL]
            )
            resolver = try AIDLTypeResolver(graph: graph)
        } catch {
            analysisFailures[Self.reason(error), default: 0] += 1
            return
        }
        analyzedInterfaces += 1
        analyzedMethods += interface.methods.count

        func generate(_ clientMethods: Set<String>) throws {
            _ = try AIDLSwiftGenerator(
                file: graph.files[0], resolver: resolver, integerConstants: graph.integerConstants,
                interfaceVersion: nil, interfaceHash: nil,
                manualParcelables: AIDLFrameworkParcelables.qualifiedNames, clientMethods: clientMethods,
                manualParcelableSwiftNames: AIDLFrameworkParcelables.swiftNames
            ).generate()
        }

        do {
            try generate([])
            generatedInterfaces += 1
        } catch {
            interfaceBlockers[Self.reason(error), default: 0] += 1
        }
        for method in interface.methods {
            do {
                try generate([method.name])
                generatedMethods += 1
            } catch {
                methodBlockers[Self.reason(error), default: 0] += 1
                if let type = Self.blockingType(error) { blockingTypes[type, default: 0] += 1 }
            }
        }
    }

    func report() -> String {
        var lines = [
            "# AOSP Swift generation coverage",
            "",
            "Interfaces found: \(interfaces)",
            "Interfaces analyzed: \(analyzedInterfaces)",
            "Interfaces generated whole: \(Self.ratio(generatedInterfaces, analyzedInterfaces))",
            "Methods generated as clients: \(Self.ratio(generatedMethods, analyzedMethods)) (of \(methods) found)",
        ]
        for (title, counts) in [
            ("Analysis failures (interfaces)", analysisFailures),
            ("Whole-interface blockers", interfaceBlockers),
            ("Client method blockers", methodBlockers),
            ("Types blocking client methods", blockingTypes),
        ] where !counts.isEmpty {
            lines += ["", "## \(title)", ""]
            lines += counts.sorted { ($0.value, $1.key) > ($1.value, $0.key) }.prefix(25).map {
                "\(String($0.value).leftPadded(to: 6))  \($0.key)"
            }
        }
        return lines.joined(separator: "\n") + "\n"
    }

    private static func ratio(_ part: Int, _ whole: Int) -> String {
        guard whole > 0 else { return "0/0" }
        return "\(part)/\(whole) (\(String(format: "%.1f", Double(part) * 100 / Double(whole)))%)"
    }

    /// The error message with quoted names removed, so failures group by cause.
    private static func reason(_ error: any Error) -> String {
        let message = (error as? AIDLSwiftGenerationError)?.message ?? String(describing: error)
        return message
            .replacingOccurrences(of: #"^/\S+: "#, with: "", options: .regularExpression)
            .replacingOccurrences(of: #" in include paths: .*$"#, with: "", options: .regularExpression)
            .replacingOccurrences(of: #"'[^']*'"#, with: "'…'", options: .regularExpression)
            .replacingOccurrences(of: #" (in|for) (method|field|parameter) '…'.*$"#, with: "", options: .regularExpression)
    }

    /// The AIDL type named by a failure caused by an unsupported or unregistered type.
    private static func blockingType(_ error: any Error) -> String? {
        guard let message = (error as? AIDLSwiftGenerationError)?.message else { return nil }
        for pattern in [
            #"unsupported Swift wire type '([^']+)'"#,
            #"register opaque parcelable '([^']+)'"#,
            #"plain structured parcelable for '([^']+)'"#,
            #"unsupported Swift field type '([^']+)'"#,
        ] {
            if let range = message.range(of: pattern, options: .regularExpression) {
                return message[range].split(separator: "'")[1].description
            }
        }
        return nil
    }
}

private func aidlFiles(in root: URL) throws -> [URL] {
    let entries = try #require(FileManager.default.enumerator(
        at: root, includingPropertiesForKeys: [.isRegularFileKey], options: [.skipsHiddenFiles]
    ))
    return entries.compactMap { $0 as? URL }
        .filter { $0.pathExtension == "aidl" }
        .sorted { $0.path < $1.path }
}

private extension String {
    func leftPadded(to width: Int) -> String {
        String(repeating: " ", count: max(0, width - count)) + self
    }
}
