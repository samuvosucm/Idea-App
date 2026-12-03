import SwiftUI

private struct HabitGroup: Identifiable {
    let label: String
    let habits: [HabitReference]
    var id: String { label }
}

struct HabitListView: View {
    let habits: [HabitReference]
    let logs: [HabitLog]
    let emptyTitle: String
    let emptySubtitle: String
    let emptySymbol: String

    @State private var showingConfiguration = false
    @State private var showingEditor = false
    @State private var shouldOpenEditor = false

    private var visibleDates: [Date] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        return (-4...0).compactMap { calendar.date(byAdding: .day, value: $0, to: today) }
    }

    private var groupedHabits: [HabitGroup] {
        let grouped = Dictionary(grouping: habits) { habit in
            habit.habit.label?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        }
        return grouped.keys.sorted { first, second in
            if first.isEmpty { return false }
            if second.isEmpty { return true }
            return first.localizedCaseInsensitiveCompare(second) == .orderedAscending
        }.map { label in
            HabitGroup(label: label, habits: (grouped[label] ?? []).sorted { $0.habit.createdAt < $1.habit.createdAt })
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.cream.ignoresSafeArea()
                VStack(alignment: .leading, spacing: 22) {
                    HStack {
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
                    .padding(.top, 4)

                    if habits.isEmpty {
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
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack(spacing: 6) {
                                        Spacer(minLength: 0)
                                        ForEach(visibleDates, id: \.self) { date in
                                            VStack(spacing: 3) {
                                                Text(String(date.formatted(.dateTime.weekday(.abbreviated)).prefix(2)))
                                                    .font(.system(size: 11, weight: .semibold))
                                                    .foregroundStyle(AppTheme.ink.opacity(0.55))
                                                Text(date.formatted(.dateTime.day()))
                                                    .font(.system(size: 12, weight: .medium))
                                                    .foregroundStyle(AppTheme.ink.opacity(0.8))
                                            }
                                            .frame(width: 28)
                                        }
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.top, 12)
                                    .padding(.bottom, 12)
                                    .padding(.horizontal, 14)
                                    .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                                    .shadow(color: .black.opacity(0.22), radius: 9, x: 0, y: 4)

                                    LazyVStack(alignment: .leading, spacing: 12) {
                                        ForEach(groupedHabits) { group in
                                            VStack(alignment: .leading, spacing: 0) {
                                                Text(group.label.isEmpty ? "Unlabeled" : group.label)
                                                    .font(.caption.weight(.bold))
                                                    .tracking(1.1)
                                                    .foregroundStyle(AppTheme.accent.opacity(0.9))
                                                    .textCase(.uppercase)
                                                    .padding(.top, 10)
                                                    .padding(.bottom, 3)
                                                ForEach(group.habits) { record in
                                                    HabitRow(
                                                        habit: record.habit,
                                                        ink: AppTheme.ink,
                                                        dates: visibleDates,
                                                        logs: logs,
                                                        showsDivider: record.id != group.habits.last?.id
                                                    )
                                                }
                                            }
                                            .padding(.horizontal, 14)
                                            .padding(.top, 8)
                                            .padding(.bottom, 10)
                                            .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                                            .shadow(color: .black.opacity(0.22), radius: 9, x: 0, y: 4)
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
            .sheet(isPresented: $showingConfiguration, onDismiss: {
                if shouldOpenEditor {
                    shouldOpenEditor = false
                    showingEditor = true
                }
            }) {
                HabitConfigurationView {
                    shouldOpenEditor = true
                    showingConfiguration = false
                }
            }
            .sheet(isPresented: $showingEditor) {
                HabitEditorView()
            }
        }
        .preferredColorScheme(.dark)
    }
}
