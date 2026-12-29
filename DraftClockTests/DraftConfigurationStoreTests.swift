//
//  DraftConfigurationStoreTests.swift
//  DraftClock
//
//  Created by Joshua Beckom on 9/19/26.
//

import Foundation
import Testing
@testable import DraftClock

struct DraftConfigurationStoreTests {
    
    @Test
    @MainActor
    func addedConfigurationPersistsToDisk() throws {
        let temporaryDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
        
        try FileManager.default.createDirectory(
            at: temporaryDirectory,
            withIntermediateDirectories: true
        )
        
        defer {
            try? FileManager.default.removeItem(
                at: temporaryDirectory
            )
        }
        
        let fileURL = temporaryDirectory
            .appendingPathComponent("saved-drafts.json")
        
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
                16:60
            ]
        )
        
        let savedDraft = SavedDraftConfiguration(
            name: "Fantasy League",
            configuration: configuration
        )
        
        let firstStore = try DraftConfigurationStore(
            fileURL: fileURL
        )
        
        try firstStore.add(savedDraft)
        
        let secondStore = try DraftConfigurationStore(
            fileURL: fileURL
        )
        
        #expect(secondStore.savedDrafts == [savedDraft])
    }
    
    
    @Test
    @MainActor
    func newStoreStartsEmptyWhenFileDoesNotExist() throws {
        let temporaryDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
        
        try FileManager.default.createDirectory(
            at: temporaryDirectory,
            withIntermediateDirectories: true
        )
        
        defer {
            try? FileManager.default.removeItem(
                at: temporaryDirectory
            )
        }
        
        let fileURL = temporaryDirectory
            .appendingPathComponent("save-drafts.json")
        
        let store = try DraftConfigurationStore(fileURL: fileURL)
        
        #expect(store.savedDrafts.isEmpty)
    }
    
    
    @Test
    @MainActor
    func multipleConfigurationsPersistToDisk() throws {
        let temporaryDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
        
        try FileManager.default.createDirectory(
            at: temporaryDirectory,
            withIntermediateDirectories: true
        )
        
        defer {
            try? FileManager.default.removeItem(at: temporaryDirectory)
        }
        
        let fileURL = temporaryDirectory
            .appendingPathComponent("saved-drafts.json")
        
        let configuration = DraftConfiguration(
            name: nil,
            teamNames: ["Team 1", "Team 2"],
            numberOfRounds: 5,
            format: .snake,
            defaultPickTime: 90,
            roundTimerOverrides: [:]
        )
        
        let firstDraft = SavedDraftConfiguration(
            name: "Fantasy League",
            configuration: configuration
        )
        
        let secondDraft = SavedDraftConfiguration(
            name: "Work Draft",
            configuration: configuration
        )
        
        let firstStore = try DraftConfigurationStore(fileURL: fileURL)
        
        try firstStore.add(firstDraft)
        try firstStore.add(secondDraft)
        
        let secondStore = try DraftConfigurationStore(fileURL: fileURL)
        
        #expect(secondStore.savedDrafts.count == 2)
        #expect(secondStore.savedDrafts.contains(firstDraft))
        #expect(secondStore.savedDrafts.contains(secondDraft))
    }
    
    
    @Test
    @MainActor
    func updatgedConfigurationPersistsToDisk() throws {
        let temporaryDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
        
        try FileManager.default.createDirectory(
            at: temporaryDirectory,
            withIntermediateDirectories: true
        )
        
        defer {
            try? FileManager.default.removeItem(at: temporaryDirectory)
        }
        
        let fileURL = temporaryDirectory
            .appendingPathComponent("save-drafts.json")
        
        let configuration = DraftConfiguration(
            name: nil,
            teamNames: ["Team 1", "Team 2"],
            numberOfRounds: 5,
            format: .snake,
            defaultPickTime: 90,
            roundTimerOverrides: [:]
        )
        
        var savedDraft = SavedDraftConfiguration(
            name: "Fantasy League",
            configuration: configuration
        )
        
        let firstStore = try DraftConfigurationStore(fileURL: fileURL)
        try firstStore.add(savedDraft)
        
        savedDraft.name = "Renamed Fantasy League"
        try firstStore.update(savedDraft)
        
        let secondStore = try DraftConfigurationStore(fileURL: fileURL)
        
        #expect(secondStore.savedDrafts.count == 1)
        #expect(secondStore.savedDrafts[0].id == savedDraft.id)
        #expect(secondStore.savedDrafts[0].name == "Renamed Fantasy League")
    }
    
    
    @Test
    @MainActor
    func deletedConfigurationRemovedFromDisk() throws {
        let temporaryDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
        
        try FileManager.default.createDirectory(
            at: temporaryDirectory,
            withIntermediateDirectories: true
        )
        
        defer {
            try? FileManager.default.removeItem(at: temporaryDirectory)
        }
        
        let fileURL = temporaryDirectory
            .appendingPathComponent("saved-drafts.json")
        
        let configuration = DraftConfiguration(
            name: nil,
            teamNames: ["Team 1", "Team 2"],
            numberOfRounds: 5,
            format: .snake,
            defaultPickTime: 90,
            roundTimerOverrides: [:]
        )
        
        let savedDraft = SavedDraftConfiguration(
            name: "Fantasy League",
            configuration: configuration
        )
        
        let firstStore = try DraftConfigurationStore(fileURL: fileURL)
        try firstStore.add(savedDraft)
        try firstStore.delete(id: savedDraft.id)
        
        let secondStore = try DraftConfigurationStore(fileURL: fileURL)
        
        #expect(secondStore.savedDrafts.isEmpty)
    }
}
