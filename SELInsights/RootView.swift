import SwiftUI

struct RootView: View {
    @StateObject private var session = WebSession()
    @State private var selection: Destination = .dashboard

    var body: some View {
        NavigationStack {
            ZStack {
                WebView(webView: session.webView)
                    .ignoresSafeArea(.container, edges: .bottom)

                if let message = session.errorMessage {
                    ContentUnavailableView {
                        Label("Unable to load", systemImage: "wifi.exclamationmark")
                    } description: {
                        Text(message)
                    } actions: {
                        Button("Try again") { session.load(selection) }
                            .buttonStyle(.borderedProminent)
                    }
                    .background(.background)
                }
            }
            .navigationTitle(session.currentTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Back", systemImage: "chevron.left") { session.goBack() }
                        .disabled(!session.canGoBack)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    if session.isLoading { ProgressView().accessibilityLabel("Loading") }
                    else { Button("Reload", systemImage: "arrow.clockwise") { session.webView.reload() } }
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                destinationBar
            }
        }
        .tint(Color(red: 0.09, green: 0.41, blue: 0.67))
        .onAppear { session.start() }
        .onChange(of: selection) { _, destination in session.load(destination) }
    }

    private var destinationBar: some View {
        HStack(spacing: 4) {
            ForEach(Destination.allCases) { destination in
                Button {
                    if selection == destination { session.load(destination) }
                    else { selection = destination }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: destination.systemImage)
                            .font(.system(size: 19, weight: .semibold))
                        Text(destination.title)
                            .font(.caption2)
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .foregroundStyle(selection == destination ? Color.accentColor : .secondary)
                .accessibilityAddTraits(selection == destination ? .isSelected : [])
            }
        }
        .padding(.horizontal, 6)
        .padding(.top, 5)
        .background(.ultraThinMaterial)
        .overlay(alignment: .top) { Divider() }
    }
}
