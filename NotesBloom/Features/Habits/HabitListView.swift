import SwiftUI

struct HabitListView: View {
    let habits: [Note]
    let emptyTitle: String
    let emptySubtitle: String
    let emptySymbol: String

    @State private var showingConfiguration = false

    private var orderedHabits: [Note] {
        habits.sorted { $0.createdAt < $1.createdAt }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.cream.ignoresSafeArea()
                VStack(alignment: .leading, spacing: 22) {
                    HStack {
                        Text(Date.now.formatted(.dateTime.weekday(.wide).month(.wide).day()).uppercased())
                            .font(.subheadline.weight(.semibold)).tracking(1.2).foregroundStyle(AppTheme.ink.opacity(0.55))
                        Spacer()
                        Button { showingConfiguration = true } label: {
                            Image(systemName: "gearshape")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundStyle(AppTheme.ink.opacity(0.7))
                                .frame(width: 40, height: 40)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Configuration")
                    }
                    .padding(.top, 8)

                    if orderedHabits.isEmpty {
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
                        GeometryReader { geometry in
                            ScrollView {
                                VStack(spacing: 0) {
                                    LazyVStack(spacing: 0) {
                                        ForEach(orderedHabits) { note in
                                            HabitRow(note: note, ink: AppTheme.ink, completionDate: .now) {
                                                note.setCompleted(!note.isCompleted(on: .now), on: .now)
                                            }
                                        }
                                    }
                                }
                                .frame(maxWidth: .infinity, minHeight: geometry.size.height, alignment: .topLeading)
                            }
                        }
                    }

                }
                .padding(.horizontal, 22).padding(.top, 16).padding(.bottom, 12)
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showingConfiguration) {
                HabitConfigurationView()
            }
        }
    }
}
