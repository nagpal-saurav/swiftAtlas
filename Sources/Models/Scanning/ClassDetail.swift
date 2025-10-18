//
//  File.swift
//  SwiftAtlas
//
//  Created by Saurav Nagpal on 03/10/25.
//

import Foundation

/// Represents a class with full dependency information within a project.
///
/// Includes both outgoing and incoming relationships to other project classes.
/// Useful for dependency visualization, refactoring analysis, and detecting cycles.
/// Represents a class with full dependency information within a project.
///
/// Includes both outgoing and incoming relationships to other project classes.
/// Useful for dependency visualization, refactoring analysis, and detecting cycles.
public struct ClassDetail {

    /// The base summary of this class, containing name and raw reference data.
    public let summary: ClassSummary

    /// List of other project classes that this class directly depends on (names only).
    public let references: [String]

    /// Structured dependency data (each dependency includes type and target).
    public let dependencies: [Dependency]

    /// List of project classes that depend on this class.
    public let incomingReferences: [String]

    /// Total number of incoming references to this class.
    public let incomingReferenceCount: Int

    /// Total number of outgoing references from this class.
    public let outgoingReferenceCount: Int

    public init(
        summary: ClassSummary,
        references: [String],
        dependencies: [Dependency],
        incomingReferences: [String]
    ) {
        self.summary = summary
        self.references = references
        self.dependencies = dependencies
        self.incomingReferences = incomingReferences
        self.incomingReferenceCount = incomingReferences.count
        self.outgoingReferenceCount = references.count
    }
}
