import Foundation

/// Data definitions of every runtime. Adding a language = adding an entry here.
enum RuntimeCatalog {
    static let home = NSHomeDirectory()

    static let python = CommandRuntime(
        id: "python", displayName: "Python 3", editorLanguage: "python", defaultEntry: "main.py",
        helloWorld: "print(\"Hello from Python!\")\n",
        install: InstallGuide(summary: String(localized: "Install Python 3 with Homebrew."), commands: ["brew install python"],
                              url: URL(string: "https://www.python.org/downloads/macos/")),
        variants: [ToolchainVariant(
            label: "CPython",
            candidates: ["/opt/homebrew/bin/python3", "/usr/local/bin/python3", "\(home)/.local/bin/python3", "xcrun:python3"],
            steps: [CommandStep(phase: .run, executable: "{tool}", arguments: ["-u", "{entry}"])]
        )]
    )

    static let node = CommandRuntime(
        id: "node", displayName: "JavaScript (Node.js)", editorLanguage: "javascript", defaultEntry: "main.js",
        helloWorld: "console.log(\"Hello from JavaScript!\");\n",
        install: InstallGuide(summary: String(localized: "Install Node.js with Homebrew."), commands: ["brew install node"],
                              url: URL(string: "https://nodejs.org/en/download")),
        variants: [ToolchainVariant(
            label: "Node.js", candidates: ["node"],
            steps: [CommandStep(phase: .run, executable: "{tool}", arguments: ["{entry}"])]
        )]
    )

    static let typescript = CommandRuntime(
        id: "typescript", displayName: "TypeScript", editorLanguage: "typescript", defaultEntry: "main.ts",
        helloWorld: "const greeting: string = \"Hello from TypeScript!\";\nconsole.log(greeting);\n",
        install: InstallGuide(summary: String(localized: "Install Deno (type-checks and runs TypeScript) or Node.js 22.18+ (runs TypeScript without type checking)."),
                              commands: ["brew install deno"], url: URL(string: "https://docs.deno.com/runtime/"),
                              dependencies: ["deno or node"]),
        variants: [
            ToolchainVariant(
                label: "Deno (type-checked)", candidates: ["deno"],
                steps: [CommandStep(phase: .run, executable: "{tool}", arguments: ["run", "--quiet", "--no-prompt", "--no-config", "--check", "{entry}"])]
            ),
            ToolchainVariant(
                label: "Node.js (type stripping)", candidates: ["node"],
                steps: [CommandStep(phase: .run, executable: "{tool}", arguments: ["--no-warnings", "{entry}"])],
                note: String(localized: "Types are erased, not checked. Install Deno to see type errors.")
            ),
        ]
    )

    static let c = CommandRuntime(
        id: "c", displayName: "C (clang)", editorLanguage: "c", defaultEntry: "main.c",
        helloWorld: "#include <stdio.h>\n\nint main(void) {\n    printf(\"Hello from C!\\n\");\n    return 0;\n}\n",
        install: InstallGuide(summary: String(localized: "Install the Xcode Command Line Tools."), commands: ["xcode-select --install"],
                              url: URL(string: "https://developer.apple.com/xcode/resources/")),
        variants: [ToolchainVariant(
            label: "Apple clang", candidates: ["xcrun:clang", "clang"],
            steps: [
                CommandStep(phase: .compile, executable: "{tool}", arguments: ["-std=c17", "-Wall", "-Wextra", "-O0", "-fno-color-diagnostics", "{sources:c}", "-o", "main", "-lm"]),
                CommandStep(phase: .run, executable: "{work}/main", arguments: []),
            ]
        )]
    )

    static let cpp = CommandRuntime(
        id: "cpp", displayName: "C++ (clang++)", editorLanguage: "cpp", defaultEntry: "main.cpp",
        helloWorld: "#include <iostream>\n\nint main() {\n    std::cout << \"Hello from C++!\" << std::endl;\n    return 0;\n}\n",
        install: InstallGuide(summary: String(localized: "Install the Xcode Command Line Tools."), commands: ["xcode-select --install"],
                              url: URL(string: "https://developer.apple.com/xcode/resources/")),
        variants: [ToolchainVariant(
            label: "Apple clang++", candidates: ["xcrun:clang++", "clang++"],
            steps: [
                CommandStep(phase: .compile, executable: "{tool}", arguments: ["-std=c++20", "-Wall", "-Wextra", "-O0", "-fno-color-diagnostics", "{sources:cpp}", "-o", "main"]),
                CommandStep(phase: .run, executable: "{work}/main", arguments: []),
            ]
        )]
    )

    static let swift = CommandRuntime(
        id: "swift", displayName: "Swift", editorLanguage: "swift", defaultEntry: "main.swift",
        helloWorld: "print(\"Hello from Swift!\")\n",
        install: InstallGuide(summary: String(localized: "Install Xcode or the Command Line Tools."), commands: ["xcode-select --install"],
                              url: URL(string: "https://www.swift.org/install/macos/")),
        variants: [ToolchainVariant(
            label: "swiftc", candidates: ["xcrun:swiftc", "swiftc"],
            steps: [
                CommandStep(phase: .compile, executable: "{tool}", arguments: ["-module-cache-path", "{work}/.mc", "-Onone", "{sources:swift}", "-o", "main"]),
                CommandStep(phase: .run, executable: "{work}/main", arguments: []),
            ]
        )]
    )

    static let java = CommandRuntime(
        id: "java", displayName: "Java", editorLanguage: "java", defaultEntry: "Main.java",
        helloWorld: "public class Main {\n    public static void main(String[] args) {\n        System.out.println(\"Hello from Java!\");\n    }\n}\n",
        install: InstallGuide(summary: String(localized: "Install a JDK (17 or newer) with Homebrew."), commands: ["brew install openjdk"],
                              url: URL(string: "https://adoptium.net/")),
        variants: [ToolchainVariant(
            label: "JDK source launcher", candidates: ["/opt/homebrew/opt/openjdk/bin/java", "java"], versionArguments: ["-version"],
            steps: [CommandStep(phase: .run, executable: "{tool}", arguments: ["-XX:-UsePerfData", "-XX:TieredStopAtLevel=1", "-Xmx256m", "-Duser.language=en", "-Duser.country=US", "{entry}"])]
        )]
    )

    static let kotlin = CommandRuntime(
        id: "kotlin", displayName: "Kotlin", editorLanguage: "kotlin", defaultEntry: "main.kt",
        helloWorld: "fun main() {\n    println(\"Hello from Kotlin!\")\n}\n",
        install: InstallGuide(summary: String(localized: "Install the Kotlin compiler (requires a JDK) with Homebrew, or let Dev Playground download it into its own folder."), commands: ["brew install kotlin"],
                              url: URL(string: "https://kotlinlang.org/docs/command-line.html"), dependencies: ["JDK"]),
        variants: [ToolchainVariant(
            label: "kotlinc", candidates: ["kotlinc", KotlinCompilerPack.candidate], versionArguments: ["-version"],
            steps: [
                CommandStep(phase: .compile, executable: "{tool}", arguments: ["{sources:kt}", "-include-runtime", "-d", "main.jar"]),
                CommandStep(phase: .run, executable: "@java", arguments: ["-Xmx256m", "-Duser.language=en", "-Duser.country=US", "-jar", "main.jar"]),
            ]
        )]
    )

    static let go = CommandRuntime(
        id: "go", displayName: "Go", editorLanguage: "go", defaultEntry: "main.go",
        helloWorld: "package main\n\nimport \"fmt\"\n\nfunc main() {\n\tfmt.Println(\"Hello from Go!\")\n}\n",
        install: InstallGuide(summary: "Install Go with Homebrew, or use the Docker image.", commands: ["brew install go"], url: URL(string: "https://go.dev/dl/")),
        variants: [ToolchainVariant(
            label: "go build", candidates: ["go"], versionArguments: ["version"],
            steps: goSteps
        ), ToolchainVariant(
            label: String(localized: "Go in Docker"), candidates: ["go"], versionArguments: ["version"], steps: goSteps,
            container: ContainerSpec(image: "golang:1-alpine", approximateSize: "≈ 380 MB",
                                     environment: ["GOCACHE": "/tmp/gocache", "GOPATH": "/tmp/go", "CGO_ENABLED": "0",
                                                   "GOTOOLCHAIN": "local", "GOTELEMETRY": "off"])
        )]
    )
    private static let goSteps = [
        CommandStep(phase: .compile, executable: "{tool}", arguments: ["build", "-o", "main", "{sources:go}"]),
        CommandStep(phase: .run, executable: "{work}/main", arguments: []),
    ]

    static let rust = CommandRuntime(
        id: "rust", displayName: "Rust", editorLanguage: "rust", defaultEntry: "main.rs",
        helloWorld: "fn main() {\n    println!(\"Hello from Rust!\");\n}\n",
        install: InstallGuide(summary: "Install Rust with rustup (installs into your home folder), or use the Docker image.",
                              commands: ["curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh"],
                              url: URL(string: "https://www.rust-lang.org/tools/install")),
        variants: [ToolchainVariant(
            label: "rustc", candidates: ["rustc"],
            steps: rustSteps
        ), ToolchainVariant(
            label: String(localized: "Rust in Docker"), candidates: ["rustc"], steps: rustSteps,
            container: ContainerSpec(image: "rust:1-alpine", approximateSize: "≈ 1.4 GB")
        )]
    )
    private static let rustSteps = [
        CommandStep(phase: .compile, executable: "{tool}", arguments: ["--edition", "2021", "-o", "main", "{entry}"]),
        CommandStep(phase: .run, executable: "{work}/main", arguments: []),
    ]

    static let php = CommandRuntime(
        id: "php", displayName: "PHP", editorLanguage: "php", defaultEntry: "main.php",
        helloWorld: "<?php\necho \"Hello from PHP!\\n\";\n",
        install: InstallGuide(summary: "Install PHP with Homebrew, or use the Docker image.", commands: ["brew install php"], url: URL(string: "https://www.php.net/downloads")),
        variants: [ToolchainVariant(
            label: "php-cli", candidates: ["php"],
            steps: [CommandStep(phase: .run, executable: "{tool}", arguments: ["{entry}"])]
        ), ToolchainVariant(
            label: String(localized: "PHP in Docker"), candidates: ["php"],
            steps: [CommandStep(phase: .run, executable: "{tool}", arguments: ["{entry}"])],
            container: ContainerSpec(image: "php:8-cli-alpine", approximateSize: "≈ 110 MB")
        )]
    )

    static let bash = CommandRuntime(
        id: "bash", displayName: "Bash", editorLanguage: "shell", defaultEntry: "main.sh",
        helloWorld: "#!/bin/bash\nname=\"Bash\"\necho \"Hello from $name!\"\n",
        install: InstallGuide(summary: String(localized: "Bash ships with macOS. Homebrew provides a newer version."), commands: ["brew install bash"],
                              url: URL(string: "https://www.gnu.org/software/bash/")),
        variants: [ToolchainVariant(
            label: "bash", candidates: ["/opt/homebrew/bin/bash", "/usr/local/bin/bash", "/bin/bash"],
            steps: [CommandStep(phase: .run, executable: "{tool}", arguments: ["{entry}"])]
        )]
    )

    static let assembly = CommandRuntime(
        id: "asm", displayName: "Assembly (AArch64)", editorLanguage: "asm", defaultEntry: "main.s",
        helloWorld: """
        // AArch64 (Apple Silicon) — calls printf from the C library.
        .globl _main
        .p2align 2
        _main:
            stp x29, x30, [sp, #-16]!
            adrp x0, msg@PAGE
            add x0, x0, msg@PAGEOFF
            bl _printf
            mov w0, #0
            ldp x29, x30, [sp], #16
            ret

        .data
        msg: .asciz "Hello from Assembly!\\n"

        """,
        install: InstallGuide(summary: String(localized: "Install the Xcode Command Line Tools. Lessons target AArch64 (Apple Silicon)."),
                              commands: ["xcode-select --install"], url: URL(string: "https://developer.arm.com/documentation/102374/latest/")),
        variants: [ToolchainVariant(
            label: "clang assembler", candidates: ["xcrun:clang", "clang"],
            steps: [
                CommandStep(phase: .compile, executable: "{tool}", arguments: ["-arch", "arm64", "{sources:s}", "-o", "main"]),
                CommandStep(phase: .run, executable: "{work}/main", arguments: []),
            ],
            note: String(localized: "Programs are assembled for arm64; on Intel Macs they run through Rosetta only if it is installed.")
        )]
    )

    static let sqlite = SQLiteRuntime()
    static let postgres = ServerSQLRuntime(server: .postgres)
    static let mysql = ServerSQLRuntime(server: .mysql)

    /// Every runtime, in display order.
    static let config = ConfigRuntime()
    static let pythonData = PythonPackRuntime(pack: .data)
    static let pythonTorch = PythonPackRuntime(pack: .torch)

    static let all: [any LanguageRuntime] = [python, pythonData, pythonTorch, node, typescript, c, cpp, swift, java, kotlin, go, rust, php, bash, assembly, sqlite, postgres, mysql, config]

    /// SQL runtimes (graded by comparing result sets instead of program output).
    static let sqlRuntimeIDs: Set<String> = ["sqlite", "postgres", "mysql"]

    /// Runtime IDs content may reference. `web` is the built-in WebKit preview, not a process runtime.
    static var knownIDs: Set<String> { Set(all.map(\.id)).union(["web"]) }

    /// Maps a Markdown fence language to a runtime ID.
    static func runtimeID(forLanguage language: String) -> String? {
        switch language.lowercased() {
        case "python", "py", "python3": "python"
        case "javascript", "js", "node", "mjs": "node"
        case "typescript", "ts": "typescript"
        case "c": "c"
        case "cpp", "c++", "cc": "cpp"
        case "swift": "swift"
        case "java": "java"
        case "kotlin", "kt": "kotlin"
        case "go", "golang": "go"
        case "rust", "rs": "rust"
        case "php": "php"
        case "bash", "sh", "shell": "bash"
        case "asm", "assembly", "s": "asm"
        case "sql", "sqlite": "sqlite"
        case "postgresql", "postgres", "pgsql", "psql": "postgres"
        case "mysql", "mariadb": "mysql"
        case "html": "web"
        case "yaml", "yml", "dockerfile": "config"
        default: nil
        }
    }

    /// Runtime for a lesson example: an explicit `runtime=` fence attribute wins over the language.
    static func runtimeID(for sample: CodeSample) -> String? {
        sample.runtime ?? runtimeID(forLanguage: sample.language)
    }

    static func defaultEntry(forRuntime id: String, language: String? = nil) -> String {
        if id == "web" { return "index.html" }
        if id == "config", language?.lowercased() == "dockerfile" { return "Dockerfile" }
        return all.first { $0.id == id }?.defaultEntry ?? "main.txt"
    }

    /// CodeMirror language name for a file.
    static func editorLanguage(forFile name: String) -> String {
        if name == "Dockerfile" { return "dockerfile" }
        switch (name as NSString).pathExtension.lowercased() {
        case "py": return "python"
        case "js", "mjs", "cjs": return "javascript"
        case "jsx": return "jsx"
        case "ts", "mts": return "typescript"
        case "tsx": return "tsx"
        case "c", "h": return "c"
        case "cpp", "cc", "cxx", "hpp", "hh": return "cpp"
        case "java": return "java"
        case "swift": return "swift"
        case "kt", "kts": return "kotlin"
        case "go": return "go"
        case "rs": return "rust"
        case "php": return "php"
        case "sh", "bash", "zsh": return "shell"
        case "s", "asm": return "asm"
        case "sql": return "sql"
        case "html", "htm": return "html"
        case "css": return "css"
        case "json": return "json"
        case "md", "markdown": return "markdown"
        case "yml", "yaml": return "yaml"
        default: return "plaintext"
        }
    }
}
