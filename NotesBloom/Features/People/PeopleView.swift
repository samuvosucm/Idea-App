import SwiftUI
import SwiftData

struct PeopleView: View {
    @Query(sort: \PersonReminder.personName, order: .forward) private var reminders: [PersonReminder]
    @State private var showingEditor = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.cream.ignoresSafeArea()
                VStack(alignment: .leading, spacing: 22) {
                    Text(Date.now.formatted(.dateTime.weekday(.wide).month(.wide).day()).uppercased())
                        .font(.subheadline.weight(.semibold))
                        .tracking(1.2)
                        .foregroundStyle(AppTheme.ink.opacity(0.55))
                        .padding(.top, 8)

                    if reminders.isEmpty {
                        Spacer()
                        VStack(spacing: 12) {
                            Image(systemName: "gift")
                                .font(.system(size: 30))
                                .foregroundStyle(AppTheme.ink.opacity(0.35))
                            Text("Keep thoughtful details here.")
                                .font(.system(.body, design: .serif))
                                .foregroundStyle(AppTheme.ink.opacity(0.65))
                            Text("Remember birthdays, gift ideas, and little things about people.")
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.ink.opacity(0.45))
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 0) {
                                ForEach(reminders) { reminder in
                                    PeopleReminderRow(reminder: reminder)
                                }
                            }
                        }
                    }

                    Button { showingEditor = true } label: {
                        Label("Add a reminder", systemImage: "plus")
                            .font(.system(.headline, design: .rounded))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(AppTheme.ink, in: RoundedRectangle(cornerRadius: 18))
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 16)
                .padding(.bottom, 12)
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showingEditor) {
                PersonReminderEditorView()
            }
        }
    }
}
