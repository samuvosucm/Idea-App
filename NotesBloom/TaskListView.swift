import SwiftUI

struct TaskListView: View {
    let tasks: [Note]
    let addButtonTitle: String
    let emptyTitle: String
    let emptySubtitle: String
    let emptySymbol: String
    let isHabitList: Bool

    @State private var showingEditor = false

    private var orderedTasks: [Note] {
        tasks.sorted { $0.createdAt > $1.createdAt }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.cream.ignoresSafeArea()
                VStack(alignment: .leading, spacing: 22) {
                    Text(Date.now.formatted(.dateTime.weekday(.wide).month(.wide).day()).uppercased())
                        .font(.subheadline.weight(.semibold)).tracking(1.2).foregroundStyle(AppTheme.ink.opacity(0.55))
                        .padding(.top, 8)

                    if orderedTasks.isEmpty {
                        Spacer()
                        VStack(spacing: 12) {
                            Image(systemName: emptySymbol)
                                .font(.system(size: 30)).foregroundStyle(AppTheme.ink.opacity(0.35))
                            Text(emptyTitle)
                                .font(.system(.body, design: .serif)).foregroundStyle(AppTheme.ink.opacity(0.65))
                            Text(emptySubtitle).font(.subheadline).foregroundStyle(AppTheme.ink.opacity(0.45))
                        }
                        .frame(maxWidth: .infinity)
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 0) {
                                ForEach(orderedTasks) { note in
                                    TaskRow(note: note, ink: AppTheme.ink, completionDate: .now) {
                                        note.setCompleted(!note.isCompleted(on: .now), on: .now)
                                    }
                                }
                            }
                        }
                    }

                    Button { showingEditor = true } label: {
                        Label(addButtonTitle, systemImage: "plus")
                            .font(.system(.headline, design: .rounded)).foregroundStyle(.white)
                            .frame(maxWidth: .infinity).padding(.vertical, 16)
                            .background(AppTheme.ink, in: RoundedRectangle(cornerRadius: 18))
                    }
                }
                .padding(.horizontal, 22).padding(.top, 16).padding(.bottom, 12)
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showingEditor) {
                NoteEditorView(startsAsDailyHabit: isHabitList)
            }
        }
    }
}
