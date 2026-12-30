#if canImport(AppKit)
import AppKit
#endif
import Foundation
import M3EUIKit
import SwiftUI
import Testing

// Renders each SwiftUI example of the guide in docs/ (DocSnippets*.swift),
// so the guide shows code that compiles and lays out; and checks that every
// example is rendered here and every SF Symbol it names exists.

@MainActor
@Suite("The guide's SwiftUI examples")
struct DocSnippetsTests {
    /// The examples that are not views, run by a test of their own.
    static let statements: Set<String> = ["haptics_setting"]

    @Test("Each example renders, light and dark", arguments: [ColorScheme.light, .dark])
    func render(scheme: ColorScheme) throws {
        for (name, view) in DocExamples.all {
            let renderer = ImageRenderer(content: view
                .m3eTheme(themeMode: scheme == .dark ? .dark : .light)
                .environment(\.colorScheme, scheme))
            // A phone's screen, for the examples that fill what they are given.
            renderer.proposedSize = ProposedViewSize(width: 390, height: 844)
            // On the Mac, ImageRenderer leaves out what AppKit draws, such as
            // glass buttons; what matters here is that each example builds
            // and lays out.
            let image = try #require(renderer.cgImage, "\(name)")
            #expect(image.width > 0 && image.height > 0, "\(name)")
        }
    }

    @Test("The haptics setting turns every haptic of the kit off, and on again")
    func hapticsSetting() {
        hapticsSettingExample(hapticsOn: false)
        #expect(!M3EHaptics.shared.isEnabled)
        hapticsSettingExample(hapticsOn: true)
        #expect(M3EHaptics.shared.isEnabled)
    }

    @Test("Every region of the snippet files is an example run here")
    func everyRegionRuns() throws {
        let regions = try Self.snippetSources().flatMap { source in
            source.split(separator: "\n").compactMap { line -> String? in
                let line = line.trimmingCharacters(in: .whitespaces)
                guard line.hasPrefix("// [START "), line.hasSuffix("]") else { return nil }
                return String(line.dropFirst("// [START ".count).dropLast())
            }
        }
        #expect(regions.count == Set(regions).count, "a region is defined twice")
        #expect(Set(regions) == Set(DocExamples.all.map(\.name)).union(Self.statements))
    }

    #if canImport(AppKit)
    @Test("Every SF Symbol the examples name exists")
    func symbolsExist() throws {
        let names = try Self.snippetSources().flatMap { source in
            ["systemImage: \"", "systemName: \""].flatMap { prefix in
                source.components(separatedBy: prefix).dropFirst().compactMap { $0.split(separator: "\"").first }
            }
        }
        #expect(!names.isEmpty)
        for name in Set(names) {
            #expect(NSImage(systemSymbolName: String(name), accessibilityDescription: nil) != nil, "\(name)")
        }
    }
    #endif

    /// The snippet files beside this one.
    static func snippetSources() throws -> [String] {
        let folder = URL(filePath: #filePath).deletingLastPathComponent()
        let thisFile = URL(filePath: #filePath).lastPathComponent
        let list = "DocExamples.swift"
        let files = try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "swift" && ![thisFile, list].contains($0.lastPathComponent) }
        #expect(!files.isEmpty)
        return try files.map { try String(contentsOf: $0, encoding: .utf8) }
    }
}
