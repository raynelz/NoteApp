//
//  Item.swift
//  NotesApp
//
//  Created by Захар Литвинчук on 17.04.2026.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
