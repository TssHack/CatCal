import Foundation

extension Bundle {
    /// Works seamlessly in both SwiftPM (`xtool`) and Xcode (`XcodeGen` / GitHub Actions) builds
    static var catCalResources: Bundle {
        #if SWIFT_PACKAGE
        return Bundle.module
        #else
        return Bundle.main
        #endif
    }
}
