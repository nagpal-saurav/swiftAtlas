//
//  File.swift
//  SwiftAtlas
//
//  Created by Saurav Nagpal on 17/10/25.
//

import Foundation
import SwiftSyntax

/// Scans a Swift syntax tree (or subtree) for method declarations.
///
/// The `MethodScanner` collects metadata about every function or initializer
/// inside a class or struct, building an array of `MethodInfo` instances.
/// This enables analysis such as counting public APIs, detecting overrides,
/// or studying code complexity at the method level.
public final class MethodScanner: SyntaxVisitor {

    // MARK: - Properties
    /// Path to the Swift file being scanned.
    private let filePath: String

    /// All methods discovered within the scanned syntax subtree.
    public private(set) var methods: [MethodInfo] = []

    // MARK: - Initialization

    /// Creates a new `MethodScanner`.
    ///
    /// - Parameters:
    ///   - filePath: Path to the Swift file being analyzed.
    public init(filePath: String) {
        self.filePath = filePath
        super.init(viewMode: .sourceAccurate)
    }

    // MARK: - Syntax Visitor Overrides

    /// Visits a function declaration and extracts key information.
    public override func visit(_ node: FunctionDeclSyntax) -> SyntaxVisitorContinueKind {
        let name = node.name.text
        let modifiers = node.modifiers.map(\.name.text)
        let accessLevel = modifiers.first(where: { ["public", "private", "internal", "fileprivate", "open"].contains($0) }) ?? "internal"
        let isStatic = modifiers.contains(where: { ["static", "class"].contains($0) })
        let isOverride = modifiers.contains("override")

        // Extract parameters
        let parameters = node.signature.parameterClause.parameters.map { param in
            param.firstName.text
        }

        // Extract return type
        let returnType = node.signature.returnClause?.type.description.trimmingCharacters(in: .whitespacesAndNewlines)

        let info = MethodInfo(
            name: name,
            accessLevel: accessLevel,
            isStatic: isStatic,
            isOverride: isOverride,
            parameters: parameters,
            returnType: returnType,
            filePath: filePath
        )
        methods.append(info)
        return .skipChildren
    }

    /// Visits an initializer declaration and captures it as a special method.
    public override func visit(_ node: InitializerDeclSyntax) -> SyntaxVisitorContinueKind {
        let modifiers = node.modifiers.map(\.name.text)
        let accessLevel = modifiers.first(where: { ["public", "private", "internal", "fileprivate", "open"].contains($0) }) ?? "internal"
        let isStatic = false
        let isOverride = modifiers.contains("override")

        let parameters = node.signature.parameterClause.parameters.map { param in
            param.firstName.text
        }

        let info = MethodInfo(
            name: "init",
            accessLevel: accessLevel,
            isStatic: isStatic,
            isOverride: isOverride,
            parameters: parameters,
            returnType: nil,
            filePath: filePath
        )
        methods.append(info)
        return .skipChildren
    }
}
