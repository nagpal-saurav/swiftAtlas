//
//  File.swift
//  SwiftAtlas
//
//  Created by Saurav Nagpal on 03/10/25.
//

import Foundation

/// Metadata describing a single parameter in a Swift method
/// or initializer declaration.
///
/// Helps in capturing full method signatures for reporting
/// and documentation.
public struct ParameterInfo {

    /// The external or argument label of the parameter.
    ///
    /// Example: `"withTitle"` in
    /// `func configure(withTitle title: String)`.
    public let label: String?

    /// The internal name of the parameter.
    ///
    /// Example: `"title"` in
    /// `func configure(withTitle title: String)`.
    public let name: String

    /// The declared type of the parameter.
    ///
    /// Example: `"String"`.
    public let type: String

    /// Whether the parameter is `inout`, `var`, `let`, or has
    /// other modifiers.
    public let modifiers: [String]

    /// Creates a new `ParameterInfo` instance.
    ///
    /// - Parameters:
    ///   - label: The argument label if present, else `nil`.
    ///   - name: The internal parameter name.
    ///   - type: The declared type of the parameter.
    ///   - modifiers: Any modifiers applied to the parameter.
    public init(
        label: String?,
        name: String,
        type: String,
        modifiers: [String]
    ) {
        self.label = label
        self.name = name
        self.type = type
        self.modifiers = modifiers
    }
}
