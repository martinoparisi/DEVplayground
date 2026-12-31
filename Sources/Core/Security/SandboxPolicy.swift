import Foundation

/// Builds the command line that confines learner code.
///
/// Sandboxed mode = macOS Seatbelt (`sandbox-exec`) profile + rlimits + watchdog:
/// - no network (inbound or outbound) except Unix sockets inside the run directory and the local practice
///   server's two loopback ports; no AppleEvents, no LaunchServices, no pasteboard
/// - writes only inside the throwaway run directory
/// - the learner's home folder is unreadable, except toolchain folders compilers need
/// - CPU-time, file-size and core-dump rlimits; wall-clock, memory and output limits enforced by `ProcessRunner`
///
/// Known limits (documented in docs/SECURITY.md): `sandbox-exec` is deprecated by Apple but still the
/// only Seatbelt entry point for non-App-Store tools; read access to system locations is allowed;
/// a fork bomb is contained by the process-group kill and CPU limit, not by a process-count limit.
enum SandboxPolicy {
    static let sandboxExec = "/usr/bin/sandbox-exec"

    static var isSupported: Bool { FileManager.default.isExecutableFile(atPath: sandboxExec) }

    /// Home sub-folders that toolchains are commonly installed into and that must stay readable.
    static let readableHomeFolders = [
        ".rustup", ".cargo", "go", ".local/share/uv", ".pyenv", ".nvm", ".deno", ".bun",
        ".sdkman", ".swiftly", ".konan", ".gradle/wrapper", "Library/Java",
    ]

    static func profile(workDirectory: String, realHome: String, loopbackPorts: [UInt16] = [],
                        extraReadable: [String] = [PythonEnvironment.root.path]) -> String {
        let extra = extraReadable.map { "(subpath \(quote($0)))" }.joined(separator: " ")
        let practice = loopbackPorts.map { "(remote ip \"localhost:\($0)\")" }.joined(separator: " ")
        let readable = readableHomeFolders
            .map { "(subpath \(quote(realHome + "/" + $0)))" }
            .joined(separator: " ")
        return """
        (version 1)
        (deny default)
        (import "bsd.sb")
        (allow process-exec)
        (allow process-fork)
        (allow signal (target same-sandbox))
        (allow process-info* (target same-sandbox))
        (allow file-read*)
        (deny file-read* (subpath \(quote(realHome))))
        (allow file-read* \(readable) \(extra))
        (allow file-read* file-write* (subpath \(quote(workDirectory))))
        (allow file-read-metadata)
        (allow file-write-data (literal "/dev/null") (literal "/dev/zero") (literal "/dev/dtracehelper") (literal "/dev/tty"))
        (allow file-ioctl)
        (allow sysctl-read)
        (allow ipc-posix-shm)
        (allow ipc-posix-sem)
        (allow user-preference-read)
        (allow iokit-open (iokit-registry-entry-class "RootDomainUserClient"))
        (allow mach-lookup
            (global-name "com.apple.system.opendirectoryd.libinfo")
            (global-name "com.apple.system.DirectoryService.libinfo_v1")
            (global-name "com.apple.system.logger")
            (global-name "com.apple.system.notification_center")
            (global-name "com.apple.logd")
            (global-name "com.apple.diagnosticd")
            (global-name "com.apple.CoreServices.coreservicesd")
            (global-name "com.apple.SecurityServer")
            (global-name "com.apple.trustd.agent")
            (global-name "com.apple.cfprefsd.daemon")
            (global-name "com.apple.cfprefsd.agent"))
        (deny network*)
        (allow network-bind network-inbound network-outbound
            (local unix-socket (subpath \(quote(workDirectory))))
            (remote unix-socket (subpath \(quote(workDirectory)))))
        \(practice.isEmpty ? "" : "(allow network-outbound \(practice))")
        """
    }

    /// Wraps `executable arguments` with rlimits and (in sandboxed mode) the Seatbelt profile.
    static func wrap(
        executable: String,
        arguments: [String],
        mode: ExecutionMode,
        workDirectory: String,
        cpuSeconds: Int,
        realHome: String = NSHomeDirectory(),
        loopbackPorts: [UInt16] = PracticeServer.shared.loopbackPorts
    ) -> (executable: String, arguments: [String]) {
        // ulimit -f is in 512-byte blocks for /bin/sh in POSIX mode: 204800 ≈ 100 MB per file.
        let script = "ulimit -c 0; ulimit -t \(cpuSeconds) 2>/dev/null; ulimit -f 204800 2>/dev/null; exec \"$@\""
        var command = ["/bin/sh", "-c", script, "devplayground"]
        if mode == .sandboxed {
            command += [sandboxExec, "-p", profile(workDirectory: workDirectory, realHome: realHome, loopbackPorts: loopbackPorts)]
        }
        command += [executable] + arguments
        return (command[0], Array(command.dropFirst()))
    }

    private static func quote(_ path: String) -> String {
        "\"" + path.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "\"", with: "\\\"") + "\""
    }
}
