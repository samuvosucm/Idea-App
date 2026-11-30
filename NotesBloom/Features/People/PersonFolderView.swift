import SwiftUI

struct PersonFolderView: View {
    let person: Person
    @State private var showingEditor = false

    var body: some View {
        Form {
            Section("Birthday") {
                Label(person.birthday.formatted(date: .long, time: .omitted), systemImage: "birthday.cake")
            }
            Section("Group") {
                Label(person.tag ?? PersonTag.friend.rawValue, systemImage: "person.2")
            }
        }
        .scrollContentBackground(.hidden)
        .background(AppTheme.cream)
        .navigationTitle(person.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit") { showingEditor = true }
            }
        }
        .toolbar(.visible, for: .navigationBar)
        .sheet(isPresented: $showingEditor) {
            PersonEditorView(person: person)
        }
    }
}
