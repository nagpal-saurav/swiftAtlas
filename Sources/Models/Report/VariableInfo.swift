//
//  File.swift
//  SwiftAtlas
//
//  Created by Saurav Nagpal on 03/10/25.
//

import Foundation

/// Metadata describing a single variable (property) declared
/// inside a Swift `class`.
///
/// Captures details like the variable name, type, and modifiers
/// so that reports can display property counts, lists, and usage.
public struct VariableInfo {
    
    /// Represents the classification of a variable discovered in Swift source code.
    ///
    /// This enum helps distinguish between different scopes of variable usage,
    /// allowing deeper analysis such as counting stored properties,
    /// detecting local variable patterns, or identifying function parameters.
    public enum Kind {

        /// A stored or computed property declared at the class or struct level.
        ///
        /// Example:
        /// ```swift
        /// class User {
        ///     var name: String       // property
        /// }
        /// ```
        case property

        /// A variable declared within a local scope, such as inside a method or closure.
        ///
        /// Example:
        /// ```swift
        /// func greet() {
        ///     let message = "Hello"  // local
        /// }
        /// ```
        case local

        /// A function or initializer parameter.
        ///
        /// Example:
        /// ```swift
        /// func greet(name: String) { // parameter
        ///     print(name)
        /// }
        /// ```
        case parameter
    }

    /// The name of the variable.
    ///
    /// Example: `"titleLabel"`.
    public let name: String

    /// The declared type of the variable.
    ///
    /// Example: `"UILabel"`.
    public let type: String

    /// Access level or other modifiers applied to the variable.
    ///
    /// Example: `"private"`, `"static"`, `"lazy"`.
    public let modifiers: [String]
    
    /// Kind of variable (property, local, parameter).
    public let kind: Kind

    /// The source line number where the variable is declared.
    ///
    /// Useful for linking back into editors or CLI reports.
    public let line: Int

    /// Creates a new `VariableInfo` instance.
    ///
    /// - Parameters:
    ///   - name: The variable’s name.
    ///   - type: The variable’s declared type.
    ///   - modifiers: Modifiers such as access control or storage keywords.
    ///   - line: The line number of the declaration.
    public init(
        name: String,
        type: String,
        modifiers: [String],
        line: Int,
        kind: Kind
    ) {
        self.name = name
        self.type = type
        self.modifiers = modifiers
        self.line = line
        self.kind = kind
    }
}
