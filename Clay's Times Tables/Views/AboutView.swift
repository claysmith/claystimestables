import SwiftUI

struct AboutView: View {
    @EnvironmentObject private var theme: ThemeStore
    @Environment(\.colorScheme) private var colorScheme

    private var palette: Palette { theme.palette(for: colorScheme) }

    var body: some View {
        VStack(spacing: 8) {
            Spacer()

            Text("About")
                .font(.system(size: 32, weight: .semibold))
                .foregroundStyle(palette.text)

            Text("Clay's Times Tables helps you memorize your multiplication facts.")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(palette.text)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)

            Text("Made by Clay Smith")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(palette.textSecondary)

            Link(destination: URL(string: "https://claysweb.design/times-tables")!) {
                Text("claysweb.design/times-tables")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(palette.text)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 16)
                    .frame(minWidth: 150)
                    .background(
                        palette.backgroundElement,
                        in: RoundedRectangle(cornerRadius: 8)
                    )
            }
            .padding(.top, 16)

            Spacer()
        }
        .frame(maxWidth: 800)
        .frame(maxWidth: .infinity)
        .background(palette.background.ignoresSafeArea())
    }
}
