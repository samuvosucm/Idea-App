import SwiftUI
import SwiftData

struct NotesHomeView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Note.createdAt, order: .reverse) private var notes: [Note]
    @State private var showingEditor = false
    @State private var searchText = ""

    private let cream = Color(red: 0.98, green: 0.96, blue: 0.92)
    private let ink = Color(red: 0.20, green: 0.23, blue: 0.20)
    private var filteredNotes: [Note] {
        guard !searchText.isEmpty else { return notes }
        return notes.filter { $0.title.localizedCaseInsensitiveContains(searchText) || $0.body.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                cream.ignoresSafeArea()
                VStack(alignment: .leading, spacing: 22) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 5) {
                            Text(Date.now.formatted(.dateTime.weekday(.wide).month(.wide).day()).uppercased())
                                .font(.caption.weight(.semibold)).tracking(1.2).foregroundStyle(ink.opacity(0.55))
                            Text("A little space\nfor your thoughts.")
                                .font(.system(size: 34, weight: .regular, design: .serif)).foregroundStyle(ink)
                        }
                        Spacer()
                        Image(systemName: "sparkle")
                            .font(.system(size: 20, weight: .medium)).foregroundStyle(Color(red: 0.76, green: 0.48, blue: 0.36))
                            .padding(14).background(.white.opacity(0.75), in: Circle())
                    }
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass").foregroundStyle(ink.opacity(0.45))
                        TextField("Find a note", text: $searchText).textInputAutocapitalization(.never)
                    }
                    .padding(14).background(.white.opacity(0.8), in: RoundedRectangle(cornerRadius: 16))

                    if filteredNotes.isEmpty {
                        Spacer()
                        VStack(spacing: 12) {
                            Image(systemName: "note.text").font(.system(size: 30)).foregroundStyle(ink.opacity(0.35))
                            Text(notes.isEmpty ? "Your notes will feel at home here." : "No notes found.")
                                .font(.system(.body, design: .serif)).foregroundStyle(ink.opacity(0.65))
                            if notes.isEmpty { Text("Tap the button below to jot something down.").font(.subheadline).foregroundStyle(ink.opacity(0.45)) }
                        }.frame(maxWidth: .infinity)
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(filteredNotes) { note in
                                    NavigationLink {
                                        NoteEditorView(note: note)
                                    } label: {
                                        NoteCard(note: note, ink: ink)
                                    }.buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    Button { showingEditor = true } label: {
                        Label("New note", systemImage: "plus")
                            .font(.system(.headline, design: .rounded)).foregroundStyle(.white)
                            .frame(maxWidth: .infinity).padding(.vertical, 16)
                            .background(ink, in: RoundedRectangle(cornerRadius: 18))
                    }
                }
                .padding(.horizontal, 22).padding(.top, 16).padding(.bottom, 12)
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showingEditor) { NoteEditorView() }
        }
        .tint(ink)
    }
}

private struct NoteCard: View {
    let note: Note
    let ink: Color
    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Text(note.title.isEmpty ? "Untitled note" : note.title).font(.system(.headline, design: .serif)).foregroundStyle(ink)
                Spacer()
                if note.reminderAt != nil { Image(systemName: "bell.badge").font(.caption).foregroundStyle(Color(red: 0.76, green: 0.48, blue: 0.36)) }
            }
            if !note.body.isEmpty { Text(note.body).font(.subheadline).foregroundStyle(ink.opacity(0.65)).lineLimit(2).frame(maxWidth: .infinity, alignment: .leading) }
            HStack(spacing: 5) {
                Text(note.createdAt.formatted(date: .abbreviated, time: .omitted))
                if let reminder = note.reminderAt { Text("·"); Label(reminder.formatted(date: .abbreviated, time: .shortened), systemImage: "bell") }
            }.font(.caption).foregroundStyle(ink.opacity(0.45))
        }
        .padding(17).background(.white.opacity(0.83), in: RoundedRectangle(cornerRadius: 18))
    }
}
