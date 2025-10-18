//
//  File.swift
//  SwiftAtlas
//
//  Created by Saurav Nagpal on 03/10/25.
//

import Foundation

/// Represents a method (function or initializer) discovered within a Swift class or struct.
///
/// `MethodInfo` provides structured metadata about each method,
/// enabling analysis such as counting public APIs, identifying overrides,
/// or mapping dependencies between classes.
///
/// This model is typically populated by a `MethodScanner` or as part of
/// the `ClassScanner`’s traversal of a class declaration node.
public struct MethodInfo {

    // MARK: - Core Properties

    /// The declared name of the method.
    ///
    /// Example: `"fetchData"`, `"init"`, or `"viewDidLoad"`.
    public let name: String

    /// The method’s access level (e.g. `public`, `internal`, `private`).
    ///
    /// Useful for identifying which methods contribute to the class’s
    /// external interface or for generating API surface reports.
    public let accessLevel: String

    /// Indicates whether the method is static or instance-based.
    ///
    /// - `true`: Declared with `static` or `class`.
    /// - `false`: Regular instance method.
    public let isStatic: Bool

    /// Indicates whether the method overrides a superclass implementation.
    public let isOverride: Bool

    /// The list of parameters declared in the method signature.
    ///
    /// Each parameter name appears in order of declaration.
    /// Example: `["userID", "completion"]`
    public let parameters: [String]

    /// The declared return type of the method, if any.
    ///
    /// Example: `"String"`, `"Void"`, or `nil` for initializers.
    public let returnType: String?

    /// The file path where this method is declared.
    ///
    /// Helpful for generating navigation links or debugging reports.
    public let filePath: String

    // MARK: - Initialization

    /// Creates a new `MethodInfo` instance.
    ///
    /// - Parameters:
    ///   - name: Method name.
    ///   - accessLevel: Visibility modifier such as `public`, `private`, etc.
    ///   - isStatic: Whether the method is static or class-level.
    ///   - isOverride: Whether this method overrides another.
    ///   - parameters: Array of parameter names.
    ///   - returnType: The declared return type.
    ///   - filePath: File where the method is defined.
    public init(
        name: String,
        accessLevel: String,
        isStatic: Bool,
        isOverride: Bool,
        parameters: [String],
        returnType: String?,
        filePath: String
    ) {
        self.name = name
        self.accessLevel = accessLevel
        self.isStatic = isStatic
        self.isOverride = isOverride
        self.parameters = parameters
        self.returnType = returnType
        self.filePath = filePath
    }
}
