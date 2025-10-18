//
//  File.swift
//  SwiftAtlas
//
//  Created by Saurav Nagpal on 03/10/25.
//

import Foundation
/// A detailed report model representing a single Swift `class`,
/// enriched with analysis data derived from `ClassInfo`.
///
/// This structure is meant to be consumed by report generators
/// (e.g., PDF or graph builders), providing both summary metrics
/// and detailed breakdowns of a class’s properties, methods,
/// and dependencies.
public struct ClassDetailReport {

    /// The simple name of the class.
    ///
    /// Example: `"MyViewController"`.
    public let className: String

    /// The name of the direct superclass if present,
    /// otherwise `nil` for root classes.
    ///
    /// Example: `"UIViewController"`.
    public let superClass: String?

    /// The total number of stored or computed properties
    /// declared inside the class.
    public let propertyCount: Int

    /// The total number of methods declared inside the class.
    ///
    /// Includes both instance methods and type methods.
    public let methodCount: Int

    /// The total number of unique external dependencies
    /// referenced by this class.
    ///
    /// Dependencies are typically other project classes or
    /// types used inside the class body.
    public let dependencyCount: Int

    /// A detailed list of variables defined in the class,
    /// including their name, type, and modifiers.
    public let variables: [VariableInfo]

    /// A detailed list of methods defined in the class,
    /// including their name, parameters, return type,
    /// and modifiers.
    public let methods: [MethodInfo]
    
    /// Absolute or relative file path where the class was found.
    ///
    /// Useful for linking back to the original source when reporting results
    /// or generating CLI tables.
    public let filePath: String

    /// The names of other classes or types referenced
    /// in this class body.
    ///
    /// Useful for building dependency graphs and identifying
    /// incoming/outgoing references.
    public let dependencies: [Dependency]

    /// Creates a new detailed report for a given class.
    ///
    /// - Parameters:
    ///   - className: The simple name of the class.
    ///   - superClass: The direct superclass, if any.
    ///   - propertyCount: Number of properties declared in the class.
    ///   - methodCount: Number of methods declared in the class.
    ///   - dependencyCount: Number of unique dependencies referenced.
    ///   - variables: Detailed variable metadata.
    ///   - methods: Detailed method metadata.
    ///   - dependencies: Names of referenced types or classes.
    public init(
        className: String,
        superClass: String?,
        filePath: String,
        propertyCount: Int,
        methodCount: Int,
        dependencyCount: Int,
        variables: [VariableInfo],
        methods: [MethodInfo],
        dependencies: [Dependency]
    ) {
        self.className = className
        self.superClass = superClass
        self.filePath = filePath
        self.propertyCount = propertyCount
        self.methodCount = methodCount
        self.dependencyCount = dependencyCount
        self.variables = variables
        self.methods = methods
        self.dependencies = dependencies
    }
}
