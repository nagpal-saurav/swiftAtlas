//
//  File.swift
//  swiftAtlas
//
//  Created by Saurav Nagpal on 18/09/25.
//

import Foundation

extension FileManager {
    /// Returns true if the given path points to a directory.
    /// - Parameter path: Absolute or relative file-system path.
    func isDirectory(atPath path: String) -> Bool {
        var isDir: ObjCBool = false
        fileExists(atPath: path, isDirectory: &isDir)
        return isDir.boolValue
    }

    /// Recursively returns all Swift source files within the directory.
    /// - Parameter path: Directory path to search.
    /// - Returns: Array of absolute file paths ending in `.swift`.
    func allSwiftFiles(inDirectory path: String) -> [String] {
        (subpaths(atPath: path) ?? [])
            .filter { $0.hasSuffix(".swift") }
            .map { (path as NSString).appendingPathComponent($0) }
    }
}
