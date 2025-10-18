//
//  File.swift
//  SwiftAtlas
//
//  Created by Saurav Nagpal on 03/10/25.
//

import Foundation
import SwiftSyntax

/// Scans a Swift source file to identify **declared variables**
/// and detect potentially **unused variables** within the file.
///
/// `VariableUsageScanner` visits all variable declarations and
/// identifier expressions, capturing variable names and their usage.
/// This scanner operates **per file** and does not analyze cross-file references.
/// For full project-wide unused detection, results should be combined across files.
public final class VariableUsageScanner: SyntaxVisitor {

    /// Absolute or relative path of the Swift file being scanned.
    private let filePath: String

    /// Converter used to map syntax positions to source line numbers.
    private let locationConverter: SourceLocationConverter

    /// All variables declared in the file.
    ///
    /// Each entry contains the variable name and its declaration line.
    public private(set) var declaredVars: [(name: String, line: Int)] = []

    /// Set of all identifier expressions encountered in the file.
    ///
    /// Used to determine if a declared variable is actually referenced
    /// within the file.
    public private(set) var usedIdentifiers: Set<String> = []

    /// Creates a new `VariableUsageScanner`.
    ///
    /// - Parameters:
    ///   - filePath: Path to the Swift source file to scan.
    ///   - tree: Parsed `SourceFileSyntax` of the file.
    public init(filePath: String, tree: some SyntaxProtocol) {
        self.filePath = filePath
        self.locationConverter = SourceLocationConverter(fileName: filePath, tree: tree)
        super.init(viewMode: .sourceAccurate)
    }

    /// Visits variable declaration patterns to collect declared variable names.
    ///
    /// - Parameter node: The `PatternBindingSyntax` node representing a variable declaration.
    /// - Returns: `.visitChildren` to traverse nested patterns (if any).
    public override func visit(_ node: PatternBindingSyntax) -> SyntaxVisitorContinueKind {
        if let ident = node.pattern.as(IdentifierPatternSyntax.self) {
            let name = ident.identifier.text
            let loc = locationConverter.location(for: ident.positionAfterSkippingLeadingTrivia)
            declaredVars.append((name, loc.line))
        }
        return .visitChildren
    }

    /// Visits identifier expressions to collect all used identifiers.
    ///
    /// - Parameter node: The `IdentifierExprSyntax` node representing an identifier usage.
    /// - Returns: `.visitChildren` to traverse child nodes.
    public override func visit(_ node: DeclReferenceExprSyntax) -> SyntaxVisitorContinueKind {
        usedIdentifiers.insert(node.baseName.text)
        return .visitChildren
    }

    /// Returns a list of variables that were declared but never referenced in the file.
    ///
    /// - Returns: An array of tuples containing variable name and declaration line.
    /// - Note: This only detects unused variables **within this file**.
    public func unusedVariables() -> [(name: String, line: Int)] {
        declaredVars.filter { !usedIdentifiers.contains($0.name) }
    }
}
