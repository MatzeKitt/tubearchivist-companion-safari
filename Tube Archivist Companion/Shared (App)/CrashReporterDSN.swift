extension CrashReporter {
    /// The address of the app's project in Rustrak, which has one per app and platform. Without it,
    /// nothing is reported. It's not a secret, as it only allows sending reports.
    #if os(macOS)
    static let projectDSN = "https://b714f716ddb3448ea674e378302c4063@rustrak.kittmedia.com/14"
    #elseif os(iOS)
    static let projectDSN = "https://f339a7947e2f432bafd2b6edfcc9a11d@rustrak.kittmedia.com/15"
    #endif
}
