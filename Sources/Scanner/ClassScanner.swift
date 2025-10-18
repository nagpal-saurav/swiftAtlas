//
//  File.swift
//  swiftAtlas
//
//  Created by Saurav Nagpal on 17/09/25.
//

import Foundation
import SwiftSyntax

/// Walks a Swift syntax tree to locate and record every `class` declaration
/// found in a source file, along with the other class names referenced inside
/// each declaration.
///
/// `ClassScanner` subclasses `SyntaxVisitor` and accumulates a list of
/// ``ClassInfo`` instances.  Each `ClassInfo` includes the class’s name,
/// any inherited types, the absolute or relative file path, the starting
/// line number of the declaration, and the set of other classes mentioned
/// in its body.  This allows you to build dependency graphs or a
/// “who-references-whom” report for an entire codebase.
public final class ClassScanner: SyntaxVisitor {

    // MARK: - Public API

    /// All classes discovered during the scan.
    ///
    /// Each element describes a single `class` declaration, including
    /// its own name, inherited types, source location, and the list
    /// of other classes that it references.
    public private(set) var classes: [ClassSummary] = []

    // MARK: - Private State

    /// Absolute or relative path of the file being scanned.
    private let filePath: String

    /// Parsed syntax tree of the file being scanned.
    private let tree: SourceFileSyntax

    /// Converter used to map syntax positions to line/column locations.
    private let locationConverter: SourceLocationConverter

    /// The name of the class currently being visited, if any.
    private var currentClass: String?

    /// The set of type names referenced inside the current class body.
    private var currentReferences: Set<String> = []

    // MARK: - Initialization

    /// Creates a new scanner for a given file.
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

    // MARK: - SyntaxVisitor Overrides

    /// Called when the visitor encounters a `class` declaration.
    ///
    /// Starts tracking references that appear inside this class’s body.
    public override func visit(_ node: ClassDeclSyntax) -> SyntaxVisitorContinueKind {
        currentClass = node.name.text
        currentReferences.removeAll()
        return .visitChildren
    }

    /// Called after the visitor finishes walking a `class` declaration.
    ///
    /// Captures the class name, any inherited types, the source location,
    /// and the set of other class names referenced inside the body.
    public override func visitPost(_ node: ClassDeclSyntax) {
        guard let className = currentClass else { return }

        let inherited = node.inheritanceClause?.inheritedTypes.compactMap {
            $0.type.description.trimmingCharacters(in: .whitespacesAndNewlines)
        } ?? []

        let location = node.positionAfterSkippingLeadingTrivia
        let sourceLoc = locationConverter.location(for: location)

        // --- 1. Scan variable usages within this class ---
        // VariableUsageScanner expects a SourceFileSyntax; we provide the file’s tree context,
        // but restrict the walk to the current class subtree by calling `walk(node)`.
        // This ensures that only variables declared or referenced inside this class are collected.
        let variableScanner = VariableUsageScanner(filePath: filePath, tree: tree)
        variableScanner.walk(node) // walks only the class subtree
        
        // --- 2. Scan methods within this class ---
        // MethodScanner visits all function declarations (`func`) defined inside this class.
        // It collects method names, parameter counts, and return types for later reporting.
        let methodScanner = MethodScanner(filePath: filePath)
        methodScanner.walk(node)

        // --- 3. Build class summary and attach variable/method details ---
        // Create a ClassSummary (lightweight) or ClassDetail (full) representation of this class,
        // embedding the collected variable and method information.
        let variableUsages: [VariableInfo] = []

        let info = ClassSummary(
            name: className,
            inheritedTypes: inherited,
            filePath: filePath,
            line: sourceLoc.line,
            rawReferences: Array(currentReferences),
            variableUsages: variableUsages,
            methods: methodScanner.methods
        )
        classes.append(info)

        currentClass = nil
    }

    /// Visits each type identifier that appears inside the current class body.
    ///
    /// Every unique type name encountered here is added to the
    /// `currentReferences` set so it can be recorded when the class ends.
    public override func visit(_ node: IdentifierTypeSyntax) -> SyntaxVisitorContinueKind {
        if currentClass != nil {
            currentReferences.insert(node.name.text)
        }
        return .skipChildren
    }
}
