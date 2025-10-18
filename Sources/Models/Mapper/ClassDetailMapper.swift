//
//  File.swift
//  SwiftAtlas
//
//  Created by Saurav Nagpal on 15/10/25.
//

import Foundation

/// Utility to map analysis results into presentation or report formats.
public struct ClassDetailMapper {

    /// Convert a single `ClassDetail` to a `ClassDetailReport`.
    public static func map(_ detail: ClassDetail) -> ClassDetailReport {
        return ClassDetailReport(className: detail.summary.name, superClass: detail.summary.superClass, filePath: detail.summary.filePath, propertyCount: detail.summary.propertyCount, methodCount: detail.summary.methods.count, dependencyCount: detail.references.count, variables: detail.summary.variableUsages, methods: detail.summary.methods, dependencies: detail.dependencies)
    }

    /// Convert an array of `ClassDetail` to `[ClassDetailReport]`.
    public static func mapAll(_ details: [ClassDetail]) -> [ClassDetailReport] {
        return details.map(map)
    }
}
