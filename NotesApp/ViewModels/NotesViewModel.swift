//
//  NotesViewModel.swift
//  NotesApp
//
//  Created by Захар Литвинчук on 17.04.2026.
//

import Foundation
import SwiftData
import Observation

@Observable
final class NotesViewModel {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func addNote(title: String, body: String) {
        let note = Note(title: title, body: body)
        modelContext.insert(note)
    }

    func updateNote(_ note: Note, title: String, body: String) {
        note.title = title
        note.body = body
        note.updatedAt = Date()
    }

    func deleteNote(_ note: Note) {
        modelContext.delete(note)
    }

    func deleteNotes(at offsets: IndexSet, in notes: [Note]) {
        for index in offsets {
            modelContext.delete(notes[index])
        }
    }
}
