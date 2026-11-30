import SwiftUI
import SwiftData

struct PersonEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var name: String
    @State private var birthday: Date
    @State private var tag: PersonTag

    private let person: Person?

    init(person: Person? = nil) {
        self.person = person
        _name = State(initialValue: person?.name ?? "")
        _birthday = State(initialValue: person?.birthday ?? .now)
        _tag = State(initialValue: PersonTag(rawValue: person?.tag ?? "") ?? .friend)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name", text: $name)
                        .textContentType(.name)
                    DatePicker("Birthday", selection: $birthday, displayedComponents: .date)
                    Picker("Tag", selection: $tag) {
                        ForEach(PersonTag.allCases) { tag in
                            Text(tag.rawValue).tag(tag)
                        }
                    }
                    .pickerStyle(.segmented)
                } footer: {
                    Text("This person’s folder can hold more details later.")
                }
            }
            .navigationTitle(person == nil ? "New person" : "Edit person")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .fontWeight(.semibold)
                        .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private func save() {
        let savedPerson: Person
        if let person {
            savedPerson = person
        } else {
            savedPerson = Person()
            context.insert(savedPerson)
        }
        savedPerson.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        savedPerson.birthday = birthday
        savedPerson.tag = tag.rawValue
        dismiss()
    }
}
