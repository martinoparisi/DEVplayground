import Foundation

/// Looks up runtimes by ID and caches their availability. Runtimes register through `RuntimeCatalog`.
actor RuntimeRegistry {
    let runtimes: [any LanguageRuntime]
    private var statuses: [String: RuntimeAvailability] = [:]

    init(runtimes: [any LanguageRuntime] = RuntimeCatalog.all) {
        self.runtimes = runtimes
    }

    nonisolated func runtime(_ id: String) -> (any LanguageRuntime)? {
        runtimes.first { $0.id == id }
    }

    func status(_ id: String) async -> RuntimeAvailability {
        if let cached = statuses[id] { return cached }
        guard let runtime = runtime(id) else { return .unsupported(String(localized: "No runtime named '\(id)'")) }
        let status = await runtime.detect()
        statuses[id] = status
        return status
    }

    /// Re-detects every runtime (e.g. after the learner installs a toolchain).
    func refresh() async -> [String: RuntimeAvailability] {
        statuses.removeAll()
        await ToolchainCache.shared.invalidate()
        await withTaskGroup(of: (String, RuntimeAvailability).self) { group in
            for runtime in runtimes {
                group.addTask { (runtime.id, await runtime.detect()) }
            }
            for await (id, status) in group { statuses[id] = status }
        }
        return statuses
    }

    func allStatuses() async -> [String: RuntimeAvailability] {
        for runtime in runtimes where statuses[runtime.id] == nil {
            statuses[runtime.id] = await runtime.detect()
        }
        return statuses
    }

    func execute(runtimeID: String, request: ExecutionRequest, onOutput: @escaping @Sendable (OutputEvent) -> Void) async -> ExecutionResult {
        guard let runtime = runtime(runtimeID) else {
            return .failure(.unsupported(String(localized: "No runtime named '\(runtimeID)'")))
        }
        return await runtime.execute(request, onOutput: onOutput)
    }
}

private extension ExecutionResult.Outcome {
    static func unsupported(_ message: String) -> Self { .unavailable(message) }
}
