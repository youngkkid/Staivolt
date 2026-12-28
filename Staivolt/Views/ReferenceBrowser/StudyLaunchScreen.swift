import SwiftUI

struct StudyLaunchScreen<NativeContent: View>: View {
    let loadingBackground: Color
    @ViewBuilder let nativeContent: () -> NativeContent
    @State private var mode: StudyDestination = .loading
    @State private var contentURL: URL?

    var body: some View {
        Group {
            switch mode {
            case .loading:
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(loadingBackground.ignoresSafeArea())
            case .nativeInterface, .webContent:
                if let contentURL {
                    ReferenceBrowserScreen(url: contentURL.absoluteString)
                } else {
                    nativeContent()
                }
            }
        }
        .task {
            guard case .loading = mode else { return }
            guard !StudyRegistrationSettings.registrationEndpoint.isEmpty else {
                mode = .nativeInterface
                return
            }
            StudyRouter.shared.determineInitialRoute { route, returnedURL in
                if case .webContent = route {
                    contentURL = returnedURL.flatMap { ReferenceWebSettings.contentURL($0) }
                }
                mode = route
            }
        }
    }
}
