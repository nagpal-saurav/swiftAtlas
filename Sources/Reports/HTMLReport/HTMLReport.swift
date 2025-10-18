//
//  File.swift
//  SwiftAtlas
//
//  Created by Saurav Nagpal on 03/10/25.
//

import Foundation

public final class HTMLReportGenerator: ReportGenerator{
    /// The input type consumed by this report generator.
    ///
    /// In its simplest form this is an array of `ClassDetailReport`, but can be
    /// extended later to include other models such as `UnusedVarInfo`
    /// or project-wide metrics.
    public typealias Input = [ClassDetailReport]
    

    /// Generates HTML report using an external HTML template.
    /// - Parameters:
    ///   - input: Array of ClassDetailReport
    ///   - outputPath: Path to write the final HTML file
    public func generate(from input: [ClassDetailReport], outputPath: String?) throws {
        guard let outputPath = outputPath else {
            return
        }
        let reportJSONData = try JSONSerialization.data(withJSONObject: input.map { r in
            [
                "className": r.className,
                "superClass": r.superClass ?? "",
                "propertyCount": r.propertyCount,
                "methodCount": r.methodCount,
                "dependencies": r.dependencies,
            ]
        }, options: .prettyPrinted)
        guard let reportJSONString = String(data: reportJSONData, encoding: .utf8) else {
            throw NSError(domain: "HTMLReportGenerator", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to encode JSON"])
        }

        // Load template
        if let templateURL = Bundle.main.url(forResource: "ReportTemplate", withExtension: "html") {
            let template = try String(contentsOf: templateURL)
            let finalHTML = template.replacingOccurrences(of: "__REPORT_JSON__", with: reportJSONString)
            try finalHTML.write(toFile: outputPath, atomically: true, encoding: .utf8)
        }
    }
}
