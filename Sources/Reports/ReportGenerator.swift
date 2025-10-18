//
//  File.swift
//  SwiftAtlas
//
//  Created by Saurav Nagpal on 03/10/25.
//

import Foundation

/// Defines a common interface for generating reports
/// from analyzed Swift source data.
public protocol ReportGenerator {
    associatedtype Input
    
    /// Generate the report at the specified output path.
    ///
    /// - Parameters:
    ///   - input: The data model to report on (e.g. list of classes).
    ///   - outputPath: Where to write the report file.
    func generate(from input: Input, outputPath: String?) throws
}
