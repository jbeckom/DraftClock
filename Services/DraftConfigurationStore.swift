//
//  DraftConfigurationStore.swift
//  DraftClock
//
//  Created by Joshua Beckom on 9/19/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class DraftConfigurationStore {
    private(set) var savedDrafts: [SavedDraftConfiguration] = []
    
    private let fileURL: URL
    
    init(fileURL : URL) throws {
        self.fileURL = fileURL
        try load()
    }
    
    
    static func live() throws -> DraftConfigurationStore {
        let applicationSupportURL = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        
        let draftClockDirectory = applicationSupportURL
            .appendingPathComponent("DraftClock", isDirectory: true)
        
        try FileManager.default.createDirectory(
            at: draftClockDirectory,
            withIntermediateDirectories: true
        )
        
        let fileURL = draftClockDirectory
            .appendingPathComponent("saved-drafts.json")
        
        return try DraftConfigurationStore(fileURL: fileURL)
    }
    
    
    private func load() throws {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            savedDrafts = []
            return
        }
        
        let data = try Data(contentsOf: fileURL)
        
        let decoder = JSONDecoder()
        savedDrafts = try decoder.decode(
            [SavedDraftConfiguration].self,
            from: data
        )
    }

    
    private func save() throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        
        let data = try encoder.encode(savedDrafts)
        
        try data.write(
            to: fileURL,
            options: .atomic
        )
    }
    
    
    func add (_ savedDraft: SavedDraftConfiguration) throws {
        savedDrafts.append(savedDraft)
        
        do {
            try save()
        } catch {
            savedDrafts.removeLast()
            throw error
        }
    }
    
    
    func update(_ savedDraft: SavedDraftConfiguration) throws {
        guard let index = savedDrafts.firstIndex(
            where: { $0.id == savedDraft.id }
        ) else {
            return
        }
        
        let originalDraft = savedDrafts[index]
        savedDrafts[index] = savedDraft
        
        do {
            try save()
        } catch {
            savedDrafts[index] = originalDraft
            throw error
        }
    }
    
    
    func delete(id: UUID) throws {
        guard let index = savedDrafts.firstIndex(
            where: { $0.id == id }
        ) else {
            return
        }
        
        let removedDraft = savedDrafts.remove(at: index)
        
        do {
            try save()
        } catch {
            savedDrafts.insert(removedDraft, at: index)
            throw error
        }
    }
}
 
