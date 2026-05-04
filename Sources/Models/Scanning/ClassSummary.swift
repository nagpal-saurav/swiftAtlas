//
//  File.swift
//  swiftAtlas
//
//  Created by Saurav Nagpal on 18/09/25.
//

import Foundation

import Foundation

/// Represents a lightweight summary of a Swift `class` or `struct`
/// declaration discovered in a single source file.
///
/// `ClassSummary` is the output of a **per-file scan** and captures
/// only the information directly obtainable from that file’s syntax tree.
/// It does **not** resolve references across the entire project.
///
/// This summary serves as the atomic building block for dependency
/// analysis, allowing higher-level aggregations such as module-level
/// or project-wide dependency graphs.
public struct ClassSummary {

    // MARK: - Core Identification

    /// The simple name of the class or struct (e.g., `MyViewController` or `UserModel`).
    public let name: String

    /// The kind of declaration represented by this summary.
    ///
    /// Possible values include:
    /// - `"class"` — for reference types
    /// - `"struct"` — for value types
    ///
    /// This distinction allows consumers of the summary (e.g., dependency graph visualizers)
    /// to style or analyze them differently.
    public let kind: String

    /// The name of the direct superclass if present,
    /// otherwise `nil` for root classes or structs.
    ///
    /// Example: `"UIViewController"`.
    public let superClass: String?

    /// A list of inherited types, including the superclass and any adopted protocols.
    ///
    /// For example, a declaration like
    /// ```swift
    /// class MyViewController: UIViewController, UITableViewDelegate
    /// ```
    /// would yield:
    /// ```swift
    /// ["UIViewController", "UITableViewDelegate"]
    /// ```
    public let inheritedTypes: [String]

    // MARK: - Source Location

    /// Absolute or relative file path where the class or struct was found.
    ///
    /// Useful for linking back to the original source when reporting results
    /// or generating CLI tables.
    public let filePath: String

    /// The starting line number of the declaration in the source file.
    ///
    /// Allows jumping directly to the declaration when displaying results.
    public let line: Int

    // MARK: - Reference and Usage Data

    /// A list of type identifiers referenced within the class or struct body.
    ///
    /// These are **raw references** collected during scanning.
    /// They may include project classes, framework classes, or external types.
    /// Filtering for project-only references is performed in post-processing.
    public let rawReferences: [String]

    /// Detailed information about all variables used within this class or struct.
    ///
    /// Each entry represents a single variable discovered
    /// by the `VariableUsageScanner`. It includes details such as the
    /// variable’s name, kind (e.g., property, local variable, parameter),
    /// and its usage context. This data is useful for
    /// dependency analysis, refactoring insights, or identifying unused
    /// or tightly coupled variables.
    public let variableUsages: [VariableInfo]

    /// Detailed information about all methods defined within this class or struct.
    ///
    /// Each entry represents a single method discovered
    /// by the `MethodScanner`. It includes details such as the method’s
    /// name, parameters, return type, access level, and usage context.
    /// This information is valuable for analyzing responsibilities,
    /// detecting large or tightly coupled methods, and performing refactoring
    /// or dependency analysis.
    public let methods: [MethodInfo]

    // MARK: - Derived Metrics

    /// Count of variables that are stored properties at the class or struct level.
    ///
    /// This is computed by filtering all variable usages where the `kind`
    /// is `.property`. Useful for summaries, dependency reports, or CLI output.
    public var propertyCount: Int {
        self.variableUsages.filter { $0.kind == .property }.count
    }

    // MARK: - Initialization

    /// Creates a new `ClassSummary`.
    ///
    /// - Parameters:
    ///   - name: Name of the class or struct.
    ///   - kind: The declaration kind, e.g., `"class"` or `"struct"`.
    ///   - inheritedTypes: List of superclass and/or adopted protocols.
    ///   - filePath: File path of the scanned source file.
    ///   - line: Starting line number of the declaration.
    ///   - rawReferences: Type identifiers referenced within the body.
    ///   - variableUsages: Detailed variable information gathered for this type.
    ///   - methods: Detailed method information gathered for this type.
    public init(
        name: String,
        kind: String,
        inheritedTypes: [String],
        filePath: String,
        line: Int,
        rawReferences: [String],
        variableUsages: [VariableInfo],
        methods: [MethodInfo]
    ) {
        self.name = name
        self.kind = kind
        self.superClass = inheritedTypes.first
        self.inheritedTypes = inheritedTypes
        self.filePath = filePath
        self.line = line
        self.rawReferences = rawReferences
        self.variableUsages = variableUsages
        self.methods = methods
    }
}
