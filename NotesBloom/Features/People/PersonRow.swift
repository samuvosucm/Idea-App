import SwiftUI

struct PersonRow: View {
    let person: Person

    var body: some View {
        NavigationLink {
            PersonFolderView(person: person)
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "person.crop.circle")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(AppTheme.ink.opacity(0.55))
                    .frame(width: 42, height: 42)
                    .background(.white.opacity(0.8), in: RoundedRectangle(cornerRadius: 13))

                VStack(alignment: .leading, spacing: 4) {
                    Text(person.name)
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(AppTheme.ink)
                }

                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppTheme.ink.opacity(0.25))
            }
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .overlay(alignment: .bottom) {
            Rectangle().fill(AppTheme.ink.opacity(0.08)).frame(height: 1)
        }
    }
}
