//
//  SavedDraftConfiguratgionTests.swift
//  DraftClock
//
//  Created by Joshua Beckom on 9/19/26.
//

import Foundation
import Testing
@testable import DraftClock

struct SavedDraftConfiguratgionTests {
    
    @Test
    @MainActor
    func configurationCanRoundTripThroughJSON() throws {
        let configuration = DraftConfiguration(
            name: "2026 Fantasy Draft",
            teamNames: [
                "Team 1",
                "Team 2",
                "Team 3",
                "Team 4"
            ],
            numberOfRounds: 16,
            format: .snake,
            defaultPickTime: 90,
            roundTimerOverrides: [
                1: 120,
                16: 60
            ]
        )
        
        let savedDraft = SavedDraftConfiguration(
            name: "Fantasy League",
            configuration: configuration
        )
        
        let encoder = JSONEncoder()
        let data = try encoder.encode(savedDraft)
        
        let decoder = JSONDecoder()
        let decodedDraft = try decoder.decode(
            SavedDraftConfiguration.self,
            from: data
        )
        
        #expect(decodedDraft == savedDraft)
    }
}
