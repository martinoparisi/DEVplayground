import Foundation

/// Educational, in-memory model of Git: working directory, staging area, commits, branches, merges
/// and conflicts. It never touches a real repository or the file system.
struct GitSimulator: Sendable {
    struct Commit: Hashable, Sendable, Identifiable {
        let id: String
        let message: String
        let parents: [String]
        let tree: [String: String]
        /// Branch the commit was created on (used for lane layout).
        let branch: String
        let sequence: Int
    }

    enum Head: Hashable, Sendable {
        case branch(String)
        case detached(String)
    }

    enum FileState: String, Sendable { case untracked, modified, staged, stagedModified = "staged+modified", deleted, conflicted, clean }

    struct Failure: Error, Sendable { let message: String }

    private(set) var initialized = false
    private(set) var working: [String: String] = [:]
    private(set) var index: [String: String] = [:]
    private(set) var commits: [String: Commit] = [:]
    private(set) var branches: [String: String] = [:]
    private(set) var head: Head = .branch("main")
    private(set) var conflicts: Set<String> = []
    private(set) var mergeTarget: (commit: String, branch: String)?
    /// Merges completed after the learner resolved at least one conflict.
    private(set) var resolvedConflictMerges = 0
    private var mergeHadConflicts = false
    private var counter = 0

    init() {}

    // MARK: Derived state

    var headCommitID: String? {
        switch head {
        case .branch(let b): branches[b]
        case .detached(let c): c
        }
    }

    var headTree: [String: String] { headCommitID.flatMap { commits[$0]?.tree } ?? [:] }
    var currentBranch: String? { if case .branch(let b) = head { b } else { nil } }
    var orderedCommits: [Commit] { commits.values.sorted { $0.sequence > $1.sequence } }

    func state(of file: String) -> FileState {
        if conflicts.contains(file) { return .conflicted }
        let w = working[file], i = index[file], h = headTree[file]
        if i == nil && h == nil { return w == nil ? .clean : .untracked }
        if w == nil { return .deleted }
        let staged = i != h
        let modified = w != i
        switch (staged, modified) {
        case (true, true): return .stagedModified
        case (true, false): return .staged
        case (false, true): return .modified
        default: return .clean
        }
    }

    var allFiles: [String] { Array(Set(working.keys).union(index.keys).union(headTree.keys)).sorted() }

    func isAncestor(_ ancestor: String, of commit: String) -> Bool { ancestors(of: commit).contains(ancestor) }

    func ancestors(of commit: String) -> Set<String> {
        var seen: Set<String> = []
        var stack = [commit]
        while let c = stack.popLast() {
            guard seen.insert(c).inserted, let node = commits[c] else { continue }
            stack += node.parents
        }
        return seen
    }

    // MARK: Command interpreter

    /// Executes one shell-like command line and returns its output. Throws `Failure` for errors.
    mutating func execute(_ line: String) throws -> String {
        let args = Self.tokenize(line)
        guard let command = args.first else { return "" }
        switch command {
        case "help": return Self.help
        case "ls": return allFilesInWorkingDirectory.joined(separator: "\n")
        case "cat":
            guard args.count == 2 else { throw Failure(message: "usage: cat <file>") }
            guard let content = working[args[1]] else { throw Failure(message: "cat: \(args[1]): No such file") }
            return content
        case "touch":
            guard args.count >= 2 else { throw Failure(message: "usage: touch <file>") }
            for f in args.dropFirst() where working[f] == nil { working[f] = "" }
            return ""
        case "rm":
            guard args.count >= 2 else { throw Failure(message: "usage: rm <file>") }
            for f in args.dropFirst() {
                guard working.removeValue(forKey: f) != nil else { throw Failure(message: "rm: \(f): No such file") }
            }
            return ""
        case "echo":
            return try echo(args)
        case "git":
            guard args.count >= 2 else { return Self.help }
            return try git(Array(args.dropFirst()))
        default:
            throw Failure(message: "\(command): command not found. Type `help` to see what this simulator supports.")
        }
    }

    private var allFilesInWorkingDirectory: [String] { working.keys.sorted() }

    private mutating func echo(_ args: [String]) throws -> String {
        // echo "text" > file   |   echo "text" >> file
        if let op = args.firstIndex(where: { $0 == ">" || $0 == ">>" }) {
            guard op + 1 < args.count else { throw Failure(message: "echo: missing file name after \(args[op])") }
            let text = args[1..<op].joined(separator: " ")
            let file = args[op + 1]
            guard Self.validFileName(file) else { throw Failure(message: "echo: invalid file name '\(file)'") }
            if args[op] == ">" || working[file] == nil { working[file] = text + "\n" } else { working[file]! += text + "\n" }
            return ""
        }
        return args.dropFirst().joined(separator: " ")
    }

    private mutating func git(_ args: [String]) throws -> String {
        let sub = args[0]
        if sub == "init" {
            if initialized { return "Reinitialized existing Git repository" }
            initialized = true
            return "Initialized empty Git repository (branch: main)"
        }
        guard initialized else { throw Failure(message: "fatal: not a git repository. Run `git init` first.") }
        switch sub {
        case "status": return status()
        case "add": return try add(Array(args.dropFirst()))
        case "commit": return try commit(Array(args.dropFirst()))
        case "log": return log(oneline: args.contains("--oneline"))
        case "branch": return try branch(Array(args.dropFirst()))
        case "checkout": return try checkout(Array(args.dropFirst()), switchMode: false)
        case "switch": return try checkout(Array(args.dropFirst()), switchMode: true)
        case "merge": return try merge(Array(args.dropFirst()))
        case "diff": return diff(staged: args.contains("--staged") || args.contains("--cached"))
        case "restore": return try restore(Array(args.dropFirst()))
        case "reset":
            guard args.contains("--hard") else { throw Failure(message: "Only `git reset --hard` is simulated. To unstage a file use `git restore --staged <file>`.") }
            index = headTree
            working = headTree
            conflicts = []
            mergeTarget = nil
            mergeHadConflicts = false
            return "HEAD is now at \(headCommitID.map { String($0.prefix(7)) } ?? "(no commits)")"
        default:
            throw Failure(message: "git: '\(sub)' is not simulated. Type `help` for the supported commands.")
        }
    }

    private func status() -> String {
        var out = [currentBranch.map { "On branch \($0)" } ?? "HEAD detached at \(headCommitID ?? "")"]
        if headCommitID == nil { out.append("\nNo commits yet") }
        if mergeTarget != nil {
            out.append(conflicts.isEmpty ? "\nAll conflicts fixed but you are still merging.\n  (use \"git commit\" to conclude merge)"
                                         : "\nYou have unmerged paths.\n  (fix conflicts and run \"git add <file>\", then \"git commit\")")
        }
        let files = allFiles
        let staged = files.filter { [.staged, .stagedModified].contains(state(of: $0)) || (index[$0] == nil && headTree[$0] != nil && !conflicts.contains($0)) }
        let unmerged = files.filter { conflicts.contains($0) }
        let notStaged = files.filter { [.modified, .stagedModified].contains(state(of: $0)) || (working[$0] == nil && index[$0] != nil) }
        let untracked = files.filter { state(of: $0) == .untracked }
        if !staged.isEmpty {
            out.append("\nChanges to be committed:")
            out += staged.map { "\t\(headTree[$0] == nil ? "new file" : index[$0] == nil ? "deleted" : "modified"):   \($0)" }
        }
        if !unmerged.isEmpty {
            out.append("\nUnmerged paths:")
            out += unmerged.map { "\tboth modified:   \($0)" }
        }
        if !notStaged.isEmpty {
            out.append("\nChanges not staged for commit:")
            out += notStaged.map { "\t\(working[$0] == nil ? "deleted" : "modified"):   \($0)" }
        }
        if !untracked.isEmpty {
            out.append("\nUntracked files:")
            out += untracked.map { "\t\($0)" }
        }
        if staged.isEmpty && notStaged.isEmpty && untracked.isEmpty && unmerged.isEmpty {
            out.append(headCommitID == nil ? "nothing to commit (create/copy files and use \"git add\" to track)" : "nothing to commit, working tree clean")
        }
        return out.joined(separator: "\n")
    }

    private mutating func add(_ paths: [String]) throws -> String {
        guard !paths.isEmpty else { throw Failure(message: "Nothing specified, nothing added.") }
        let targets = paths.contains(".") || paths.contains("-A") || paths.contains("--all") ? allFiles : paths
        for f in targets {
            if let content = working[f] {
                index[f] = content
            } else if index[f] != nil || headTree[f] != nil {
                index[f] = nil
            } else {
                throw Failure(message: "fatal: pathspec '\(f)' did not match any files")
            }
            conflicts.remove(f)
        }
        return ""
    }

    private mutating func commit(_ args: [String]) throws -> String {
        var message: String?
        var all = false
        var i = 0
        while i < args.count {
            switch args[i] {
            case "-m": i += 1; message = i < args.count ? args[i] : nil
            case "-am": all = true; i += 1; message = i < args.count ? args[i] : nil
            case "-a": all = true
            default: break
            }
            i += 1
        }
        if all {
            for f in allFiles where index[f] != nil || headTree[f] != nil { index[f] = working[f] }
        }
        guard conflicts.isEmpty else { throw Failure(message: "error: Committing is not possible because you have unmerged files (\(conflicts.sorted().joined(separator: ", "))).") }
        guard let message, !message.isEmpty else { throw Failure(message: "Aborting commit due to empty commit message. Use git commit -m \"message\".") }
        guard index != headTree || mergeTarget != nil else { throw Failure(message: "nothing to commit, working tree clean") }
        var parents = headCommitID.map { [$0] } ?? []
        if let target = mergeTarget { parents.append(target.commit) }
        let id = makeID(message, parents)
        let branch = currentBranch ?? "detached"
        commits[id] = Commit(id: id, message: message, parents: parents, tree: index, branch: branch, sequence: counter)
        moveHead(to: id)
        if mergeTarget != nil && mergeHadConflicts { resolvedConflictMerges += 1 }
        mergeTarget = nil
        mergeHadConflicts = false
        let changed = Set(index.keys).union(commits[parents.first ?? ""]?.tree.keys ?? [:].keys)
            .filter { index[$0] != commits[parents.first ?? ""]?.tree[$0] }.count
        return "[\(branch) \(id.prefix(7))] \(message)\n \(changed) file\(changed == 1 ? "" : "s") changed"
    }

    private func log(oneline: Bool) -> String {
        guard let start = headCommitID else { return "fatal: your current branch does not have any commits yet" }
        let reachable = ancestors(of: start)
        let list = orderedCommits.filter { reachable.contains($0.id) }
        return list.map { c in
            let labels = branches.filter { $0.value == c.id }.keys.sorted().map { name in currentBranch == name ? "HEAD -> \(name)" : name }
            let decoration = labels.isEmpty ? "" : " (\(labels.joined(separator: ", ")))"
            return oneline ? "\(c.id.prefix(7))\(decoration) \(c.message)"
                : "commit \(c.id)\(decoration)\(c.parents.count > 1 ? "\nMerge: \(c.parents.map { String($0.prefix(7)) }.joined(separator: " "))" : "")\n\n    \(c.message)\n"
        }.joined(separator: "\n")
    }

    private mutating func branch(_ args: [String]) throws -> String {
        if args.isEmpty {
            let names = Set(branches.keys).union(currentBranch.map { [$0] } ?? [])
            return names.sorted().map { ($0 == currentBranch ? "* " : "  ") + $0 }.joined(separator: "\n")
        }
        if args[0] == "-d" || args[0] == "-D" {
            guard args.count == 2 else { throw Failure(message: "usage: git branch -d <name>") }
            let name = args[1]
            guard let target = branches[name] else { throw Failure(message: "error: branch '\(name)' not found.") }
            guard name != currentBranch else { throw Failure(message: "error: Cannot delete branch '\(name)' checked out.") }
            if args[0] == "-d", let h = headCommitID, !isAncestor(target, of: h) {
                throw Failure(message: "error: The branch '\(name)' is not fully merged. Use -D to delete it anyway.")
            }
            branches[name] = nil
            return "Deleted branch \(name) (was \(target.prefix(7)))."
        }
        let name = args[0]
        guard Self.validBranchName(name) else { throw Failure(message: "fatal: '\(name)' is not a valid branch name.") }
        guard branches[name] == nil else { throw Failure(message: "fatal: a branch named '\(name)' already exists.") }
        guard let h = headCommitID else { throw Failure(message: "fatal: Not a valid object name: 'HEAD'. Commit first.") }
        branches[name] = h
        return ""
    }

    private mutating func checkout(_ args: [String], switchMode: Bool) throws -> String {
        guard !args.isEmpty else { throw Failure(message: "usage: git \(switchMode ? "switch" : "checkout") <branch>") }
        let create = args[0] == "-b" || args[0] == "-c"
        let name = create ? (args.count > 1 ? args[1] : "") : args[0]
        if create {
            guard Self.validBranchName(name) else { throw Failure(message: "fatal: '\(name)' is not a valid branch name.") }
            guard branches[name] == nil else { throw Failure(message: "fatal: a branch named '\(name)' already exists.") }
            if let h = headCommitID { branches[name] = h }
            head = .branch(name)
            return "Switched to a new branch '\(name)'"
        }
        if let target = branches[name] {
            try moveWorkingTree(to: target)
            head = .branch(name)
            return "Switched to branch '\(name)'"
        }
        if !switchMode, let commit = commits.keys.first(where: { $0.hasPrefix(name) && name.count >= 4 }) {
            try moveWorkingTree(to: commit)
            head = .detached(commit)
            return "Note: switching to '\(commit.prefix(7))'. You are in 'detached HEAD' state."
        }
        throw Failure(message: "error: pathspec '\(name)' did not match any branch known to git")
    }

    /// Git refuses to switch when a locally changed file differs between the two commits.
    private mutating func moveWorkingTree(to commit: String) throws {
        guard mergeTarget == nil else { throw Failure(message: "error: you need to resolve your current merge first (commit or `git reset --hard`).") }
        guard let target = commits[commit]?.tree else { return }
        let current = headTree
        let localChanges = allFiles.filter { working[$0] != current[$0] || index[$0] != current[$0] }
        let blocked = localChanges.filter { target[$0] != current[$0] && !(current[$0] == nil && working[$0] != nil && index[$0] == nil && target[$0] == nil) }
        guard blocked.isEmpty else {
            throw Failure(message: "error: Your local changes to the following files would be overwritten by checkout:\n\t\(blocked.joined(separator: "\n\t"))\nPlease commit your changes or restore them before you switch branches.")
        }
        var newWorking = target, newIndex = target
        for f in localChanges {
            newWorking[f] = working[f]
            newIndex[f] = index[f]
        }
        working = newWorking
        index = newIndex
    }

    private mutating func merge(_ args: [String]) throws -> String {
        if args.first == "--abort" {
            guard mergeTarget != nil else { throw Failure(message: "fatal: There is no merge to abort.") }
            working = headTree; index = headTree; conflicts = []; mergeTarget = nil; mergeHadConflicts = false
            return "Merge aborted."
        }
        guard let name = args.first else { throw Failure(message: "usage: git merge <branch>") }
        guard mergeTarget == nil else { throw Failure(message: "error: a merge is already in progress.") }
        guard let theirs = branches[name] else { throw Failure(message: "merge: \(name) - not something we can merge") }
        guard let ours = headCommitID else { throw Failure(message: "fatal: no commits on the current branch yet.") }
        guard index == headTree && working == headTree else {
            throw Failure(message: "error: Your local changes would be overwritten by merge. Commit or restore them first.")
        }
        if isAncestor(theirs, of: ours) { return "Already up to date." }
        if isAncestor(ours, of: theirs) {
            moveHead(to: theirs)
            working = commits[theirs]!.tree
            index = working
            return "Updating \(ours.prefix(7))..\(theirs.prefix(7))\nFast-forward"
        }
        let base = mergeBase(ours, theirs).flatMap { commits[$0]?.tree } ?? [:]
        let o = commits[ours]!.tree, t = commits[theirs]!.tree
        var result: [String: String] = [:]
        var conflicted: Set<String> = []
        for f in Set(o.keys).union(t.keys).union(base.keys) {
            let b = base[f], ov = o[f], tv = t[f]
            if ov == tv { result[f] = ov }
            else if ov == b { result[f] = tv }
            else if tv == b { result[f] = ov }
            else {
                conflicted.insert(f)
                result[f] = "<<<<<<< HEAD\n\(ov ?? "")=======\n\(tv ?? "")>>>>>>> \(name)\n"
            }
        }
        working = result
        if conflicted.isEmpty {
            index = result
            mergeTarget = (theirs, name)
            let message = "Merge branch '\(name)'"
            _ = try commit(["-m", message])
            return "Merge made by the 'ort' strategy."
        }
        index = result.filter { !conflicted.contains($0.key) }.merging(o.filter { conflicted.contains($0.key) }) { a, _ in a }
        conflicts = conflicted
        mergeTarget = (theirs, name)
        mergeHadConflicts = true
        return conflicted.sorted().map { "CONFLICT (content): Merge conflict in \($0)" }.joined(separator: "\n")
            + "\nAutomatic merge failed; fix conflicts and then commit the result."
    }

    private func mergeBase(_ a: String, _ b: String) -> String? {
        let common = ancestors(of: a).intersection(ancestors(of: b))
        return common.max { (commits[$0]?.sequence ?? 0) < (commits[$1]?.sequence ?? 0) }
    }

    private func diff(staged: Bool) -> String {
        let from = staged ? headTree : index
        let to = staged ? index : working
        let files = Set(from.keys).union(to.keys).sorted().filter { from[$0] != to[$0] && (staged || index[$0] != nil || headTree[$0] != nil) }
        return files.map { f in
            var out = ["diff --git a/\(f) b/\(f)"]
            let a = (from[f] ?? "").split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
            let b = (to[f] ?? "").split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
            for line in Self.lineDiff(a, b) where !line.isEmpty { out.append(line) }
            return out.joined(separator: "\n")
        }.joined(separator: "\n")
    }

    private mutating func restore(_ args: [String]) throws -> String {
        let staged = args.contains("--staged")
        let files = args.filter { !$0.hasPrefix("--") }
        guard !files.isEmpty else { throw Failure(message: "fatal: you must specify path(s) to restore") }
        for f in files {
            if staged { index[f] = headTree[f] } else {
                guard index[f] != nil || headTree[f] != nil else { throw Failure(message: "error: pathspec '\(f)' did not match any file(s) known to git") }
                working[f] = index[f]
            }
        }
        return ""
    }

    private mutating func moveHead(to commit: String) {
        switch head {
        case .branch(let b): branches[b] = commit
        case .detached: head = .detached(commit)
        }
    }

    private mutating func makeID(_ message: String, _ parents: [String]) -> String {
        counter += 1
        var hash: UInt64 = 0xcbf29ce484222325
        for byte in "\(counter)|\(message)|\(parents.joined(separator: ","))".utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x100000001b3
        }
        return String(format: "%016llx", hash) + String(format: "%08x", counter)
    }

    // MARK: Helpers

    static func tokenize(_ line: String) -> [String] {
        var tokens: [String] = []
        var current = ""
        var quote: Character?
        var hasToken = false
        for ch in line {
            if let q = quote {
                if ch == q { quote = nil } else { current.append(ch) }
            } else if ch == "\"" || ch == "'" {
                quote = ch; hasToken = true
            } else if ch.isWhitespace {
                if hasToken { tokens.append(current); current = ""; hasToken = false }
            } else if ch == ">" {
                if hasToken { tokens.append(current); current = ""; hasToken = false }
                if tokens.last == ">" { tokens[tokens.count - 1] = ">>" } else { tokens.append(">") }
            } else {
                current.append(ch); hasToken = true
            }
        }
        if hasToken { tokens.append(current) }
        return tokens
    }

    static func validFileName(_ name: String) -> Bool {
        !name.isEmpty && !name.contains("/") && name != "." && name != ".."
    }

    static func validBranchName(_ name: String) -> Bool {
        !name.isEmpty && !name.hasPrefix("-") && !name.contains(" ") && !name.contains("..") && name.count <= 60
    }

    /// Minimal LCS-based unified-style diff lines (“+added”, “-removed”, “ context”).
    static func lineDiff(_ a: [String], _ b: [String]) -> [String] {
        let n = a.count, m = b.count
        guard n * m <= 250_000 else { return a.map { "-" + $0 } + b.map { "+" + $0 } }
        var lcs = Array(repeating: Array(repeating: 0, count: m + 1), count: n + 1)
        for i in stride(from: n - 1, through: 0, by: -1) {
            for j in stride(from: m - 1, through: 0, by: -1) {
                lcs[i][j] = a[i] == b[j] ? lcs[i + 1][j + 1] + 1 : max(lcs[i + 1][j], lcs[i][j + 1])
            }
        }
        var out: [String] = []
        var i = 0, j = 0
        while i < n && j < m {
            if a[i] == b[j] { out.append(" " + a[i]); i += 1; j += 1 }
            else if lcs[i + 1][j] >= lcs[i][j + 1] { out.append("-" + a[i]); i += 1 }
            else { out.append("+" + b[j]); j += 1 }
        }
        out += a[i...].map { "-" + $0 } + b[j...].map { "+" + $0 }
        return out
    }

    static let help = """
    Simulated commands (nothing touches a real repository):
      ls · cat <file> · touch <file> · rm <file>
      echo "text" > <file>     write a file      echo "text" >> <file>   append a line
      git init · git status · git add <file>|. · git commit -m "message" · git commit -am "message"
      git log [--oneline] · git diff [--staged]
      git branch [name] · git branch -d <name> · git checkout <branch>|-b <name> · git switch [-c] <name>
      git merge <branch> · git merge --abort · git restore [--staged] <file> · git reset --hard
    """
}

/// Guided Git Lab missions; each checks the simulator state.
struct GitMission: Identifiable, Sendable {
    let id: String
    let title: String
    let goal: String
    let steps: [String]
    let isComplete: @Sendable (GitSimulator) -> Bool

    static let all: [GitMission] = [
        GitMission(
            id: "first-commit", title: String(localized: "Your first commit"),
            goal: String(localized: "Create a repository with a committed README.md."),
            steps: ["git init", "echo \"# My project\" > README.md", "git status", "git add README.md", "git commit -m \"Add README\"", "git log --oneline"],
            isComplete: { sim in sim.commits.values.contains { $0.tree["README.md"] != nil } }
        ),
        GitMission(
            id: "feature-branch", title: String(localized: "Feature branch and merge"),
            goal: String(localized: "Commit on a branch called feature, then bring it into main."),
            steps: ["git switch -c feature", "echo \"print('hi')\" > app.py", "git add app.py", "git commit -m \"Add app\"", "git switch main", "git merge feature"],
            isComplete: { sim in
                guard let f = sim.branches["feature"], let m = sim.branches["main"], f != sim.commits.values.min(by: { $0.sequence < $1.sequence })?.id else { return false }
                return sim.isAncestor(f, of: m)
            }
        ),
        GitMission(
            id: "conflict", title: String(localized: "Resolve a merge conflict"),
            goal: String(localized: "Change the same line on two branches, merge, fix the conflict and commit the merge."),
            steps: ["git switch -c idea", "echo \"color = blue\" > settings.txt", "git add settings.txt", "git commit -m \"Blue\"", "git switch main", "echo \"color = red\" > settings.txt", "git add settings.txt", "git commit -m \"Red\"", "git merge idea", "echo \"color = purple\" > settings.txt", "git add settings.txt", "git commit -m \"Merge idea\""],
            isComplete: { sim in sim.resolvedConflictMerges > 0 }
        ),
    ]
}
