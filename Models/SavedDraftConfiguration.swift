//
//  SavedDraftConfiguration.swift
//  DraftClock
//
//  Created by Joshua Beckom on 9/18/26.
//

import Foundation

struct SavedDraftConfiguration: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var configuration: DraftConfiguration
    
    init(
        id: UUID = UUID(),
        name: String,
        configuration: DraftConfiguration
    ) {
        self.id = id
        self.name = name
        self.configuration = configuration
    }
}
