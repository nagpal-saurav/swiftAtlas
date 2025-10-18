//
//  File.swift
//  SwiftAtlas
//
//  Created by Saurav Nagpal on 18/09/25.
//

import Foundation

extension String {
    func padded(to width: Int) -> String {
        self.padding(toLength: width, withPad: " ", startingAt: 0)
    }
}
