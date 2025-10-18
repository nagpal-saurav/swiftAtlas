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
    /// - Parameters:
    ///   - summaries: Array of `ClassSummary` representing each parsed class.
    ///   - projectClassNames: Set of all class names in the project.
    /// - Returns: Array of `ClassDetail` with both outgoing and incoming dependencies.
    public func buildClassDependencies(
        from summaries: [ClassSummary],
        projectClassNames: Set<String>
    ) -> [ClassDetail] {

        // MARK: 1️⃣ Build reverse map for incoming references
        var reverseMap: [String: [String]] = [:]

        for summary in summaries {
            let className = summary.name
            let superClassName = summary.superClass

            // Filter references: only project classes, exclude superclass for now
            let outgoingRefs = summary.rawReferences.filter { ref in
                projectClassNames.contains(ref) && ref != superClassName
            }

            // Update reverse map (for incoming dependencies)
            for ref in outgoingRefs {
                reverseMap[ref, default: []].append(className)
            }
        }

        // MARK: 2️⃣ Build ClassDetail objects
        return summaries.map { summary in
            let className = summary.name
            let superClassName = summary.superClass

            var dependencies: [Dependency] = []

            // 2a. Add inheritance dependency if superclass is in project
            if let superClass = superClassName, projectClassNames.contains(superClass) {
                dependencies.append(Dependency(targetClass: superClass, type: .inheritance))
            }

            // 2b. Add other references (excluding self and superclass)
            let outgoingRefs = summary.rawReferences.filter { ref in
                projectClassNames.contains(ref) &&
                ref != className &&
                ref != superClassName
            }

            dependencies.append(contentsOf: outgoingRefs.map { ref in
                Dependency(targetClass: ref, type: .localUsage)
            })

            // 2c. Collect incoming references
            let incoming = reverseMap[className] ?? []

            // 2d. Return ClassDetail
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
