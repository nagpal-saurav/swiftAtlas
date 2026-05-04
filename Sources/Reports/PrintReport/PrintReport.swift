//
//  File.swift
//  SwiftAtlas
//
//  Created by Saurav Nagpal on 13/10/25.
//

import Foundation

public final class PrintReportGenerator: ReportGenerator {
    /// The input type consumed by this report generator.
    ///
    /// In its simplest form this is an array of `ClassDetailReport`, but can be
    /// extended later to include other models such as `UnusedVarInfo`
    /// or project-wide metrics.
    public typealias Input = [ClassDetailReport]
    
    /// Print the report on the console using the given analysis results.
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
    public func generate(from input: [ClassDetailReport], outputPath: String?) throws {
        guard !input.isEmpty else {
            print("No classes found.")
            return
        }
        
        let nameWidth = input.map { $0.className.count }.max() ?? 4
        let fileWidth = input.map { ($0.filePath as NSString).lastPathComponent.count }.max() ?? 4
        
        let header = [ "Class".padded(to: nameWidth),
                       "FileName".padded(to: fileWidth),
            "SuperClass".padded(to: nameWidth),
            "Dependency"
        ].joined(separator: "  ")
        print(header)
        print(String(repeating: "-", count: header.count))
        
        for classReport in input {
            let superClass   = classReport.superClass ?? "NA"
            let paddedName = classReport.className.padded(to: nameWidth)
            let paddedSuperClass = superClass.padded(to: nameWidth)
            let fileName  = (classReport.filePath as NSString).lastPathComponent
            let paddedFileName = fileName.padded(to: fileWidth)
            // Format dependencies into single-line text
            let classDependencies = classReport.dependencies.filter { $0.type != .inheritance }
            let dependencies = classDependencies.map { dep in
                return "\(dep.type.rawValue): \(dep.targetClass)"
            }.joined(separator: ", ")
            print("\(paddedName)  \(paddedFileName) \(paddedSuperClass)  \(dependencies)")
        }
    }
}
