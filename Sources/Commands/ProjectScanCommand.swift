//
//  File.swift
//  swiftAtlas
//
//  Created by Saurav Nagpal on 18/09/25.
//

import Foundation
import ArgumentParser
import SwiftSyntax
import SwiftParser

import Foundation
import ArgumentParser

/// A CLI subcommand that scans a Swift project and prints a table
/// of discovered classes and their dependency relationships.
///
/// Example:
/// ```bash
/// swift run swiftAtlas scan-project /path/to/Sources
/// ```
struct ProjectScanCommand: ParsableCommand {
    
    static let configuration = CommandConfiguration(
        commandName: "scan-project",
        abstract: "Recursively scan a Swift project and list all class declarations with dependencies."
    )
    
    /// Path to a single file or directory of Swift sources.
    @Argument(help: "Path to the Swift source file or directory to scan.")
    var path: String
    
    /// Executes the scan.
    func run() throws {
        print("🔍 Scanning project at: \(path)")
        var scanner = ProjectScanner(rootFolder: path)
        let allDetails: [ClassDetail] = try scanner.scan()
        
        if allDetails.isEmpty {
            print("⚠️  No classes found.")
            return
        }
        let detailReports = ClassDetailMapper.mapAll(allDetails)
        let reportGenerator = PrintReportGenerator()
        _ = try reportGenerator.generate(from: detailReports, outputPath: nil)
    }
}
