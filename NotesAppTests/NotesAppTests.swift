//
//  NotesAppTests.swift
//  NotesAppTests
//
//  Created by Захар Литвинчук on 17.04.2026.
//

import Testing
import SwiftData
import Foundation
@testable import NotesApp

// MARK: - Note Model Tests

@Suite("Note Model Tests")
struct NoteModelTests {

    @Test("Создание заметки с дефолтными значениями")
    func noteCreationWithDefaults() {
        let note = Note()
        #expect(note.title == "")
        #expect(note.body == "")
        #expect(note.id != UUID(uuidString: "00000000-0000-0000-0000-000000000000")!)
    }

    @Test("Создание заметки с явными значениями")
    func noteCreationWithValues() {
        let id = UUID()
        let title = "Тестовый заголовок"
        let body = "Тестовый текст заметки"
        let date = Date()

        let note = Note(id: id, title: title, body: body, createdAt: date, updatedAt: date)

        #expect(note.id == id)
        #expect(note.title == title)
        #expect(note.body == body)
        #expect(note.createdAt == date)
        #expect(note.updatedAt == date)
    }

    @Test("UUID уникален для каждой заметки")
    func noteUUIDsAreUnique() {
        let note1 = Note()
        let note2 = Note()
        #expect(note1.id != note2.id)
    }

    @Test("Дата создания и обновления инициализируются")
    func noteDatesAreInitialized() {
        let before = Date()
        let note = Note()
        let after = Date()
        #expect(note.createdAt >= before)
        #expect(note.createdAt <= after)
        #expect(note.updatedAt >= before)
        #expect(note.updatedAt <= after)
    }
}

// MARK: - NotesViewModel Tests

@Suite("NotesViewModel Tests")
struct NotesViewModelTests {

    private func makeContainer() throws -> ModelContainer {
        let schema = Schema([Note.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        return try ModelContainer(for: schema, configurations: [config])
    }

    private func fetchNotes(context: ModelContext) throws -> [Note] {
        let descriptor = FetchDescriptor<Note>()
        return try context.fetch(descriptor)
    }

    @MainActor @Test("Добавление заметки увеличивает количество на 1")
    func addNoteIncreasesCount() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let viewModel = NotesViewModel(modelContext: context)

        viewModel.addNote(title: "Заголовок", body: "Текст")

        let notes = try fetchNotes(context: context)
        #expect(notes.count == 1)
    }

    @MainActor @Test("Добавленная заметка содержит корректные данные")
    func addNoteStoresCorrectData() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let viewModel = NotesViewModel(modelContext: context)

        viewModel.addNote(title: "Мой заголовок", body: "Мой текст")

        let notes = try fetchNotes(context: context)
        let note = try #require(notes.first)
        #expect(note.title == "Мой заголовок")
        #expect(note.body == "Мой текст")
    }

    @MainActor @Test("Обновление заметки меняет title и body")
    func updateNoteChangesData() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let viewModel = NotesViewModel(modelContext: context)

        viewModel.addNote(title: "Старый заголовок", body: "Старый текст")
        let notes = try fetchNotes(context: context)
        let note = try #require(notes.first)

        viewModel.updateNote(note, title: "Новый заголовок", body: "Новый текст")

        #expect(note.title == "Новый заголовок")
        #expect(note.body == "Новый текст")
    }

    @MainActor @Test("Обновление заметки меняет дату updatedAt")
    func updateNoteChangesUpdatedAt() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let viewModel = NotesViewModel(modelContext: context)

        let oldDate = Date(timeIntervalSinceNow: -60)
        let note = Note(title: "Тест", body: "Тест", createdAt: oldDate, updatedAt: oldDate)
        context.insert(note)

        viewModel.updateNote(note, title: "Обновлено", body: "Обновлено")

        #expect(note.updatedAt > oldDate)
    }

    @MainActor @Test("Удаление заметки уменьшает количество на 1")
    func deleteNoteDecreasesCount() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let viewModel = NotesViewModel(modelContext: context)

        viewModel.addNote(title: "Удалить меня", body: "")
        let notes = try fetchNotes(context: context)
        let note = try #require(notes.first)

        viewModel.deleteNote(note)

        let remaining = try fetchNotes(context: context)
        #expect(remaining.isEmpty)
    }

    @MainActor @Test("Удаление по IndexSet удаляет правильные заметки")
    func deleteNotesByIndexSet() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let viewModel = NotesViewModel(modelContext: context)

        viewModel.addNote(title: "Заметка 1", body: "")
        viewModel.addNote(title: "Заметка 2", body: "")
        viewModel.addNote(title: "Заметка 3", body: "")

        var notes = try fetchNotes(context: context)
        #expect(notes.count == 3)

        viewModel.deleteNotes(at: IndexSet([0]), in: notes)

        notes = try fetchNotes(context: context)
        #expect(notes.count == 2)
    }

    @MainActor @Test("Сохранённые заметки загружаются из хранилища")
    func savedNotesLoadFromStorage() throws {
        let container = try makeContainer()
        let context = container.mainContext
        let viewModel = NotesViewModel(modelContext: context)

        viewModel.addNote(title: "Персистентная заметка", body: "Данные сохранены")
        try context.save()

        let loaded = try fetchNotes(context: context)
        #expect(loaded.count == 1)
        #expect(loaded.first?.title == "Персистентная заметка")
        #expect(loaded.first?.body == "Данные сохранены")
    }
}
