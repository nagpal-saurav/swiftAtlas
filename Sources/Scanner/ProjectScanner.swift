//
//  File.swift
//  SwiftAtlas
//
//  Created by Saurav Nagpal on 26/09/25.
//

import Foundation
import SwiftSyntax
import SwiftParser

/// Scans a project folder recursively for Swift files and builds detailed class information.
public struct ProjectScanner {

    /// Root folder to scan.
    public let rootFolder: String

    /// All enriched class details found in the folder.
    private(set) var allDetails: [ClassDetail] = []

    /// Creates a new folder scanner.
    /// - Parameter rootFolder: Root URL of the project folder.
    public init(rootFolder: String) {
        self.rootFolder = rootFolder
    }

    /// Perform the full project scan.
    /// - Returns: A list of `ClassDetail` with inter-class reference info.
    public mutating func scan() throws -> [ClassDetail] {
        // Step 1. Parse all files → raw summaries
        let allSwiftFiles = getAllSwiftFilesAt(rootFolder: rootFolder)
        var allSummaries: [ClassSummary] = []

        for file in allSwiftFiles {
            let sourceText = try String(contentsOfFile: file)
            let syntaxTree = Parser.parse(source: sourceText)
            let scanner = ClassScanner(filePath: file, tree: syntaxTree)
            scanner.walk(syntaxTree)
            if file.contains("SwiftUINavigationController.swift") {
                print("*************************\(file)**************\n")
                print("**************\(scanner.classes)**************\n")
            }
            allSummaries.append(contentsOf: scanner.classes)
        }

        // Step 2. Derive [ClassDetail] from summaries
        let projectClassNames = Set(allSummaries.map { $0.name })
        self.allDetails = self.buildClassDependencies(from: allSummaries, projectClassNames: projectClassNames)
        return self.allDetails
    }

    // MARK: - Private helpers
    /// Builds detailed class dependency information for a project.
    ///
    /// Detects:
    /// - Inheritance relationships (only within project)
    /// - Local usage dependencies (property, variable, or type references)
    /// - Incoming references for reverse lookup
    ///
    /// - Parameters:
    ///   - summaries: Array of parsed `ClassSummary` objects.
    ///   - projectClassNames: Set of class names defined in the project.
    /// - Returns: Array of `ClassDetail` with dependency relationships.
    public func buildClassDependencies(
        from summaries: [ClassSummary],
        projectClassNames: Set<String>
    ) -> [ClassDetail] {

        var reverseMap: [String: [String]] = [:]
        let loweredProjectNames = Set(projectClassNames.map { $0.lowercased() })

        // MARK: Build reverse dependency index
        for summary in summaries {
            let className = summary.name
            let outgoingRefs = summary.rawReferences
            for ref in outgoingRefs {
                reverseMap[ref, default: []].append(className)
            }
        }

        // MARK: Build ClassDetails
        return summaries.map { summary in
            let className = summary.name
            let lowerName = className.lowercased()
            var dependencies: [Dependency] = []

            // 🟩 Add inheritance dependency *only* if superclass is in project
            if let superClass = summary.superClass,
               loweredProjectNames.contains(superClass.lowercased()) {
                dependencies.append(
                    Dependency(targetClass: superClass, type: .inheritance)
                )
            }

            // 🟦 Add local usage dependencies (excluding superclass & self)
            let outgoingRefs = summary.rawReferences
                .filter { loweredProjectNames.contains($0.lowercased()) }

            dependencies.append(contentsOf: outgoingRefs.map {
                Dependency(targetClass: $0, type: .localUsage)
            })

            // 🟨 Collect incoming references
            let incoming = reverseMap[className] ?? []

            return ClassDetail(
                summary: summary,
                references: outgoingRefs,
                dependencies: dependencies,
                incomingReferences: incoming
            )
        }
    }

    /// Recursively collect all `.swift` files.
    private func getAllSwiftFilesAt(rootFolder: String) -> [String] {
        let fileManager = FileManager.default
        var swiftFiles: [String] = []

        guard let enumerator = fileManager.enumerator(atPath: rootFolder) else { return [] }

        for case let file as String in enumerator {
            if file.hasSuffix(".swift") {
                swiftFiles.append((rootFolder as NSString).appendingPathComponent(file))
            }
        }
        return swiftFiles
    }
}
