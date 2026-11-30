import SwiftUI
import SwiftData

struct PeopleView: View {
    @Query(sort: \Person.name, order: .forward) private var people: [Person]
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

                    if people.isEmpty {
                        Spacer()
                        VStack(spacing: 12) {
                            Image(systemName: "person.2")
                                .font(.system(size: 30))
                                .foregroundStyle(AppTheme.ink.opacity(0.35))
                            Text("Keep people close.")
                                .font(.system(.body, design: .serif))
                                .foregroundStyle(AppTheme.ink.opacity(0.65))
                            Text("Create a folder for someone to remember the details that matter.")
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.ink.opacity(0.45))
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(alignment: .leading, spacing: 18) {
                                ForEach(PersonTag.allCases) { tag in
                                    let peopleForTag = people.filter { ($0.tag ?? PersonTag.friend.rawValue) == tag.rawValue }
                                    if !peopleForTag.isEmpty {
                                        VStack(alignment: .leading, spacing: 0) {
                                            Text(tag.rawValue.uppercased())
                                                .font(.caption.weight(.semibold))
                                                .tracking(1.2)
                                                .foregroundStyle(AppTheme.ink.opacity(0.48))
                                                .padding(.bottom, 4)
                                            ForEach(peopleForTag) { person in
                                                PersonRow(person: person)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Button { showingEditor = true } label: {
                        Label("Add a person", systemImage: "plus")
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
                PersonEditorView()
            }
        }
    }
}
