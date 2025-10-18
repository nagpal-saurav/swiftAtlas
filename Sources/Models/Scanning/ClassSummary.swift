//
//  File.swift
//  swiftAtlas
//
//  Created by Saurav Nagpal on 18/09/25.
//

import Foundation

/// Represents a lightweight summary of a Swift `class` declaration
/// discovered in a single source file.
///
/// `ClassSummary` is the output of a **per-file scan** and captures
/// only the information directly obtainable from that file’s syntax tree.
/// It does **not** resolve references across the entire project.
public struct ClassSummary {

    /// The simple name of the class (e.g., `MyViewController`).
    public let name: String
    
    /// The name of the direct superclass if present,
    /// otherwise `nil` for root classes.
    ///
    /// Example: `"UIViewController"`.
    public let superClass: String?

    /// A list of inherited types, including the superclass and any adopted protocols.
    ///
    /// For example, a declaration like
    /// `class MyViewController: UIViewController, UITableViewDelegate`
    /// would yield `["UIViewController", "UITableViewDelegate"]`.
    public let inheritedTypes: [String]

    /// Absolute or relative file path where the class was found.
    ///
    /// Useful for linking back to the original source when reporting results
    /// or generating CLI tables.
    public let filePath: String

    /// The starting line number of the class declaration in the source file.
    ///
    /// Allows jumping directly to the declaration when displaying results.
    public let line: Int

    /// A list of type identifiers referenced within the class body.
    ///
    /// These are **raw references** collected during scanning.
    /// They may include project classes, framework classes, or external types.
    /// Filtering for project-only references is done during post-processing.
    public let rawReferences: [String]

    /// Detailed information about all variables used within this class.
    ///
    /// Each entry in this array represents a single variable discovered
    /// by the `VariableUsageScanner`. It includes details such as the
    /// variable’s name, kind (e.g., property, local variable, parameter),
    /// and its usage context within the class. This data is useful for
    /// dependency analysis, refactoring insights, or identifying unused
    /// or tightly coupled variables.
    public let variableUsages: [VariableInfo]

    /// Detailed information about all methods defined within this class.
    ///
    /// Each entry in this array represents a single method discovered
    /// by the `MethodScanner`. It includes details such as the method’s
    /// name, parameters, return type, access level, and its usage context
    /// within the class. This information is valuable for analyzing class
    /// responsibilities, detecting large or tightly coupled methods, and
    /// performing refactoring or dependency analysis.
    public let methods: [MethodInfo]
    
    /// Count of variables that are class-level stored properties.
    ///
    /// This is computed by filtering all variable usages where the `kind`
    /// is `.property`. Useful for summaries, dependency reports, or CLI output.
    public var propertyCount: Int {
        self.variableUsages.filter { $0.kind == .property }.count
    }

    /// Creates a new `ClassSummary`.
    ///
    /// - Parameters:
    ///   - name: Name of the class.
    ///   - inheritedTypes: List of superclass and/or adopted protocols.
    ///   - filePath: File path of the scanned source file.
    ///   - line: Starting line number of the class declaration.
    ///   - rawReferences: Type identifiers referenced within the class body.
    ///   - variableUsages: Detailed variable information gathered for this class.
    public init(
        name: String,
        inheritedTypes: [String],
        filePath: String,
        line: Int,
        rawReferences: [String],
        variableUsages: [VariableInfo],
        methods: [MethodInfo]
    ) {
        self.name = name
        self.superClass = inheritedTypes.first
        self.inheritedTypes = inheritedTypes
        self.filePath = filePath
        self.line = line
        self.rawReferences = rawReferences
        self.variableUsages = variableUsages
        self.methods = methods
    }
}
