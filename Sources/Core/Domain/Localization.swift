import Foundation

/// UI text for values computed in code (enum titles, status messages). Looks the English key up in the
/// app's string catalog and falls back to the key itself (e.g. in the test bundle).
func L(_ key: String) -> String {
    Bundle.main.localizedString(forKey: key, value: key, table: nil)
}
