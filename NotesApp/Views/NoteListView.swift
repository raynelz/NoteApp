//
//  NoteListView.swift
//  NotesApp
//
//  Created by Захар Литвинчук on 17.04.2026.
//

import SwiftUI
import SwiftData

struct NoteListView: View {
    @Environment(NotesViewModel.self) private var viewModel
    @Query(sort: \Note.updatedAt, order: .reverse) private var notes: [Note]
    @State private var isShowingEditor = false

    var body: some View {
        NavigationStack {
            Group {
                if notes.isEmpty {
                    ContentUnavailableView(
                        "Нет заметок",
                        systemImage: "note.text",
                        description: Text("Нажмите «+», чтобы создать первую заметку")
                    )
                    .accessibilityIdentifier("empty-state")
                } else {
                    List {
                        ForEach(notes) { note in
                            NavigationLink(destination: NoteDetailView(note: note)) {
                                NoteRowView(note: note)
                            }
                        }
                        .onDelete { offsets in
                            viewModel.deleteNotes(at: offsets, in: notes)
                        }
                    }
                    .accessibilityIdentifier("notes-list")
                }
            }
            .navigationTitle("Заметки")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        isShowingEditor = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityIdentifier("add-note-button")
                }
            }
            .sheet(isPresented: $isShowingEditor) {
                NoteEditorView(mode: .create)
            }
        }
    }
}

private struct NoteRowView: View {
    let note: Note

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(note.title.isEmpty ? "Без заголовка" : note.title)
                .font(.headline)
                .lineLimit(1)
            if !note.body.isEmpty {
                Text(note.body)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            Text(note.updatedAt.formatted(date: .abbreviated, time: .shortened))
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 2)
    }
}

#Preview {
    NoteListView()
        .modelContainer(for: Note.self, inMemory: true)
        .environment(NotesViewModel(modelContext: try! ModelContainer(for: Note.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true)).mainContext))
}
