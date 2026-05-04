//
//  File.swift
//  swiftAtlas
//
//  Created by Saurav Nagpal on 17/09/25.
//

import Foundation
import SwiftSyntax

/// Walks a Swift syntax tree to locate and record every `class` **and** `struct`
/// declaration found in a source file, along with other type references inside
/// each declaration.
///
/// The scanner produces an array of ``ClassSummary`` instances, one per type.
/// Each summary includes:
/// - The type’s name
/// - Its inherited or conformed types
/// - The absolute or relative file path
/// - The starting line number of the declaration
/// - The set of other types referenced in its body
///
/// This data can be used to build dependency graphs, visualize relationships,
/// or perform coupling analysis across an entire codebase.
///
/// Example use:
/// ```swift
/// let tree = try SyntaxParser.parse(sourceURL)
/// let scanner = ClassScanner(filePath: sourceURL.path, tree: tree)
/// scanner.walk(tree)
/// let summaries = scanner.classes
/// ```
public final class ClassScanner: SyntaxVisitor {

    // MARK: - Public API

    /// All classes and structs discovered during the scan.
    ///
    /// Each element describes a single declaration, including
    /// its own name, inherited types, source location, and the list
    /// of other classes or structs it references.
    public private(set) var classes: [ClassSummary] = []

    // MARK: - Private State

    /// Absolute or relative path of the file being scanned.
    private let filePath: String

    /// Parsed syntax tree of the file being scanned.
    private let tree: SourceFileSyntax

    /// Converter used to map syntax positions to line/column locations.
    private let locationConverter: SourceLocationConverter

    /// The name of the class or struct currently being visited, if any.
    private var currentTypeName: String?

    /// The set of type names referenced inside the current type body.
    private var currentReferences: Set<String> = []

    // MARK: - Initialization

    /// Creates a new scanner for a given Swift source file.
    ///
    /// - Parameters:
    ///   - filePath: Path to the Swift source file.
    ///   - tree: Parsed syntax tree of that file.
    public init(filePath: String, tree: SourceFileSyntax) {
        self.filePath = filePath
        self.tree = tree
        self.locationConverter = SourceLocationConverter(
            fileName: filePath,
            tree: tree
        )
        super.init(viewMode: .sourceAccurate)
    }

    // MARK: - SyntaxVisitor Overrides (Classes)

    /// Called when the visitor encounters a `class` declaration.
    ///
    /// Starts tracking references that appear inside this class’s body.
    public override func visit(_ node: ClassDeclSyntax) -> SyntaxVisitorContinueKind {
        startTracking(for: node.name.text)
        return .visitChildren
    }

    /// Called after finishing traversal of a `class` declaration.
    ///
    /// Captures the class name, inherited types, source location,
    /// and other types referenced inside its body.
    public override func visitPost(_ node: ClassDeclSyntax) {
        finishTracking(
            name: node.name.text,
            kind: "class",
            inherited: node.inheritanceClause?.inheritedTypes.compactMap {
                $0.type.description.trimmingCharacters(in: .whitespacesAndNewlines)
            } ?? [],
            position: node.positionAfterSkippingLeadingTrivia
        )
    }

    // MARK: - SyntaxVisitor Overrides (Structs)

    /// Called when the visitor encounters a `struct` declaration.
    ///
    /// SwiftUI `View` types and data models often appear as structs,
    /// so including them ensures a complete dependency map.
    public override func visit(_ node: StructDeclSyntax) -> SyntaxVisitorContinueKind {
        startTracking(for: node.name.text)
        return .visitChildren
    }

    /// Called after finishing traversal of a `struct` declaration.
    ///
    /// Records the struct name, any inherited protocols,
    /// its source location, and all referenced types.
    public override func visitPost(_ node: StructDeclSyntax) {
        finishTracking(
            name: node.name.text,
            kind: "struct",
            inherited: node.inheritanceClause?.inheritedTypes.compactMap {
                $0.type.description.trimmingCharacters(in: .whitespacesAndNewlines)
            } ?? [],
            position: node.positionAfterSkippingLeadingTrivia
        )
    }

    // MARK: - Type Reference Collection

    /// Visits each identifier type that appears inside the current type body.
    ///
    /// Every unique type name encountered here is added to the `currentReferences` set.
    public override func visit(_ node: IdentifierTypeSyntax) -> SyntaxVisitorContinueKind {
        if currentTypeName != nil {
            currentReferences.insert(node.name.text)
        }
        return .skipChildren
    }

    // MARK: - Private Helpers

    /// Begins tracking a new type declaration.
    private func startTracking(for name: String) {
        currentTypeName = name
        currentReferences.removeAll()
    }

    /// Finishes tracking a type declaration and creates its summary.
    ///
    /// - Parameters:
    ///   - name: The name of the type (class or struct).
    ///   - kind: A string describing the declaration kind, e.g. `"class"` or `"struct"`.
    ///   - inherited: Names of inherited or conformed types.
    ///   - position: Absolute position of the declaration in the file.
    private func finishTracking(
        name: String,
        kind: String,
        inherited: [String],
        position: AbsolutePosition
    ) {
        guard let currentTypeName else { return }

        let sourceLoc = locationConverter.location(for: position)

        // Variable and method scanners are optional extensions that
        // extract additional information from this type’s subtree.
        let variableScanner = VariableUsageScanner(filePath: filePath, tree: tree)
        let methodScanner = MethodScanner(filePath: filePath)
        variableScanner.walk(tree)
        methodScanner.walk(tree)

        // Filter out self-references and inherited types.
        var filteredRefs = currentReferences
        filteredRefs.remove(currentTypeName)
        inherited.forEach { filteredRefs.remove($0) }

        let info = ClassSummary(
            name: currentTypeName,
            kind: kind,
            inheritedTypes: inherited,
            filePath: filePath,
            line: sourceLoc.line,
            rawReferences: Array(filteredRefs),
            variableUsages: [], // can be filled from variableScanner if needed
            methods: methodScanner.methods
        )
        classes.append(info)

        self.currentTypeName = nil
    }
}
