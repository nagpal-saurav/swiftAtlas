//
//  File.swift
//  SwiftAtlas
//
//  Created by Saurav Nagpal on 18/10/25.
//

import Foundation

/// Represents a specific dependency relationship between two project classes.
public struct Dependency: Hashable, Codable {

    /// The name of the class this dependency points to.
    public let targetClass: String

    /// The nature of the dependency (e.g. inheritance, property, protocol conformance, etc.).
    public let type: DependencyType

    public init(targetClass: String, type: DependencyType) {
        self.targetClass = targetClass
        self.type = type
    }
}

/// Enum describing the type of relationship between two classes.
public enum DependencyType: String, Codable {
    case inheritance
    case protocolConformance
    case property
    case methodParameter
    case methodReturn
    case localUsage
    case unknown
}
