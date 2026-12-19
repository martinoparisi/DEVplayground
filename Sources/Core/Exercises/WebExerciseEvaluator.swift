import WebKit

/// Grades HTML/CSS/JS exercises: loads the learner's files in an offscreen WKWebView and evaluates each
/// test's JavaScript assertion against the rendered page.
@MainActor
enum WebExerciseEvaluator {
    static func evaluate(_ exercise: Exercise, files: [SourceFile]) async -> EvaluationReport {
        var report = EvaluationReport(exerciseID: exercise.id)
        report.failedChecks = ExerciseEvaluator.failedChecks(exercise.checks, files: files)
        let start = Date()
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("DevPlaygroundWeb-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        do {
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            for file in files {
                let components = file.name.split(separator: "/")
                guard !file.name.hasPrefix("/"), !components.contains("..") else { continue }
                let url = dir.appendingPathComponent(file.name)
                try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
                try file.contents.write(to: url, atomically: true, encoding: .utf8)
            }
        } catch {
            report.unavailable = String(localized: "Could not prepare the page: \(error.localizedDescription)")
            return report
        }

        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        WebLibraries.configure(configuration)
        PracticeServer.shared.reset()
        let web = WKWebView(frame: CGRect(x: 0, y: 0, width: 1024, height: 768), configuration: configuration)
        let loader = NavigationWaiter()
        web.navigationDelegate = loader
        web.loadFileURL(dir.appendingPathComponent(exercise.entryFile), allowingReadAccessTo: dir)
        let loaded = await loader.wait(timeout: 10)
        guard loaded else {
            report.unavailable = String(localized: "The page did not finish loading.")
            return report
        }
        try? await Task.sleep(for: .milliseconds(150)) // let DOMContentLoaded handlers and timers settle
        // Pages using JSX are compiled after load: wait for them (and for React's first render).
        _ = try? await web.callAsyncJavaScript("if (window.DPJSX) { await window.DPJSX.ready; await new Promise(r => setTimeout(r, 50)); } return true;",
                                               arguments: [:], contentWorld: .page)

        for (index, test) in exercise.tests.enumerated() {
            let assertion = test.assertion ?? "false"
            var passed = false
            var message: String?
            do {
                // The assertion is passed as data and evaluated by the page: statements are allowed, the last one's value counts,
                // and a returned promise is awaited (for checks that load the page in a narrow iframe).
                // A check that never settles fails after 8 s instead of hanging the evaluation.
                let script = """
                    const timeout = new Promise((_, reject) => setTimeout(() => reject(new Error("the check did not finish within 8 seconds")), 8000));
                    return Boolean(await Promise.race([Promise.resolve(window.eval(assertion)), timeout]));
                    """
                let value = try await web.callAsyncJavaScript(script, arguments: ["assertion": assertion], contentWorld: .page)
                passed = (value as? Bool) ?? ((value as? NSNumber)?.boolValue ?? false)
                if !passed { message = String(localized: "Check failed: \(test.name)") }
            } catch {
                // WebKit's own description is just "A JavaScript exception occurred"; the useful text is in userInfo.
                let js = (error as NSError).userInfo["WKJavaScriptExceptionMessage"] as? String
                var text = String(localized: "Error while checking: \(js ?? error.localizedDescription)")
                if let js, js.contains("null") || js.contains("undefined") {
                    text += "\n" + String(localized: "An element or value the check looks for doesn't exist yet — compare your markup with the description.")
                }
                message = text
            }
            report.tests.append(TestOutcome(id: index, name: test.name, hidden: test.hidden, passed: passed, input: "",
                                            expected: nil, actual: "", message: message))
        }
        report.duration = Date().timeIntervalSince(start)
        return report
    }
}

@MainActor
private final class NavigationWaiter: NSObject, WKNavigationDelegate {
    private var continuation: CheckedContinuation<Bool, Never>?
    private var done = false

    func wait(timeout: TimeInterval) async -> Bool {
        await withCheckedContinuation { c in
            if done { c.resume(returning: true); return }
            continuation = c
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(timeout))
                self.finish(false)
            }
        }
    }

    private func finish(_ ok: Bool) {
        done = true
        continuation?.resume(returning: ok)
        continuation = nil
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) { finish(true) }

    /// Only the initial page load is allowed: a form submission or link click during the checks would
    /// replace the page (and its JavaScript context) under the running assertion.
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction,
                 decisionHandler: @escaping @MainActor (WKNavigationActionPolicy) -> Void) {
        let initial = !done && navigationAction.navigationType == .other
        let sameDocument = navigationAction.request.url?.absoluteString.hasPrefix((webView.url?.absoluteString ?? "") + "#") ?? false
        decisionHandler(initial || sameDocument || navigationAction.targetFrame?.isMainFrame == false ? .allow : .cancel)
    }
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) { finish(false) }
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) { finish(false) }
}
