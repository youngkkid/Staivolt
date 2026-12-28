import Foundation

@MainActor

final class StudyRouter {
    static let shared = StudyRouter()

    private let networkService: StudyRegistrationService
    private let dataCache: StudyDecisionStore

    private init() {
        self.networkService = StudyRegistrationService.shared
        self.dataCache = StudyDecisionStore.shared
    }

    func determineInitialRoute(completion: @escaping (StudyDestination, String?) -> Void) {
        if dataCache.wasRegistrationAttempted {
            #if DEBUG
            print("[WebView registration] using saved decision, web address present=\(dataCache.hasContentURL)")
            #endif
            if dataCache.hasContentURL, let cachedURL = dataCache.contentURL {
                completion(.webContent, cachedURL)
            } else {
                completion(.nativeInterface, nil)
            }
            return
        }

        networkService.performRegistration { mode, url in
            completion(mode, url)
        }
    }
}

enum StudyDestination: Sendable {
    case nativeInterface
    case webContent
    case loading
}
