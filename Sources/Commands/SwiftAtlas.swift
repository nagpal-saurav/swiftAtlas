//
//  File.swift
//  SwiftAtlas
//
//  Created by Saurav Nagpal on 18/09/25.
//

import ArgumentParser
import Foundation

struct SwiftAtlas: ParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "swiftAtlas – analyze Swift source files",
        subcommands: [
            ProjectScanCommand.self
        ]
    )

    func run() throws {
        // call your analyzer and print results
    }
}
