//
//  File.swift
//  SwiftAtlas
//
//  Created by Saurav Nagpal on 03/10/25.
//

import Foundation
import PDFKit

/// Generates a PDF report summarizing results from source analysis.
///
/// `PDFReportGenerator` is responsible for taking a collection of
/// `ClassInfo` (and potentially other analysis models in the future)
/// and rendering them into a human-readable PDF file. This can include
/// tables of classes, inheritance hierarchies, reference counts, and
/// unused variable findings.
///
/// By separating reporting from scanning, this type makes it easy to
/// plug in different output formats (e.g. GraphViz, JSON) without
/// changing the analysis logic.
///
/// Example usage:
/// ```swift
/// let pdf = PDFReportGenerator()
/// try pdf.generate(from: infos, outputPath: "/MyProject/report.pdf")
/// ```
public struct PDFReportGenerator: ReportGenerator {
    /// The input type consumed by this report generator.
    ///
    /// In its simplest form this is an array of `ClassDetailReport`, but can be
    /// extended later to include other models such as `UnusedVarInfo`
    /// or project-wide metrics.
    public typealias Input = [ClassDetailReport]
    
    /// Creates a new `PDFReportGenerator`.
    ///
    /// Instances are lightweight and stateless, so they can be reused
    /// across multiple report generations.
    public init() {}
    
    /// Generates a PDF report from the given analysis results.
    ///
    /// - Parameters:
    ///   - input: A collection of `ClassInfo` representing discovered
    ///     classes in the project, along with their inheritance,
    ///     references, and source locations.
    ///   - outputPath: The filesystem path where the PDF file should be
    ///     written. Any existing file at this path will be replaced.
    ///
    /// - Throws: An error if the PDF cannot be created or written.
    ///
    /// - Note: This method produces a simple, text-oriented report.
    ///   For more advanced layouts (tables, graphs, styled sections),
    ///   integrate with PDFKit’s drawing APIs or Core Graphics.
    public func generate(from input: [ClassDetailReport], outputPath: String?) throws  {
        guard let outputPath = outputPath else { return }
        let pdfDoc = PDFDocument()
        
        // Create a single page with basic text layout
        let page = PDFPage()
        let text = input.map { "\($0.className)  (\($0.filePath):\($0.methodCount))" }
                        .joined(separator: "\n")
        
        // TODO: Draw the text using Core Graphics into the PDF page
        // Placeholder only; real implementation would require rendering
        // attributed strings into a PDF context.
        print("PDF Report Placeholder:\n\(text)")
        
        pdfDoc.insert(page, at: 0)
        pdfDoc.write(to: URL(fileURLWithPath: outputPath))
    }
}
