import SwiftUI
import SwiftData

struct HabitsView: View {
    @Query(sort: \Note.createdAt, order: .reverse) private var notes: [Note]

    private var habits: [Note] {
        notes.filter { $0.repeatsDaily == true }
    }

    var body: some View {
        HabitListView(
            habits: habits,
            emptyTitle: "Your daily habits will show up here.",
            emptySubtitle: "Add a habit to get started.",
            emptySymbol: "repeat"
        )
    }
}

struct HabitConfigurationView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Habits") {
                    NavigationLink {
                        HabitEditorView()
                    } label: {
                        Label("Add a habit", systemImage: "plus.circle")
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(AppTheme.cream)
            .navigationTitle("Configuration")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .tint(AppTheme.ink)
    }
}
