## Packaging

An Electron app ships its own copy of Chromium and Node, packaged per platform: a `.app`/`.dmg` for macOS, an installer for Windows, `.deb`/`.rpm`/AppImage for Linux. **Electron Forge** (official) or **electron-builder** handle packaging, icons and installers.

```bash norun
npm init electron-app@latest my-notes -- --template=vite
cd my-notes
npm start            # run in development
npm run make         # build installers for the current platform into out/make
```

## Code signing

Operating systems warn about (or block) unsigned apps. macOS requires a Developer ID certificate **and notarization** by Apple; Windows uses Authenticode certificates. Signing proves the update you download really comes from the developer — essential for auto-updates.

## Auto-updates and versions

Apps check a feed (GitHub Releases, an S3 bucket, a custom server) for a newer version, download it in the background and install on restart. Deciding "is this newer?" means comparing **semantic versions** — `MAJOR.MINOR.PATCH` with an optional pre-release tag — correctly, which plain string comparison gets wrong:

```js
console.log("1.10.0" > "1.9.0");   // false! strings compare character by character

const parse = v => v.replace(/^v/, "").split("-")[0].split(".").map(Number);
function isNewer(candidate, current) {
  const [a, b] = [parse(candidate), parse(current)];
  for (let i = 0; i < 3; i++) if (a[i] !== b[i]) return a[i] > b[i];
  return false;
}
console.log(isNewer("1.10.0", "1.9.0"), isNewer("v2.0.0", "2.0.0"), isNewer("1.2.3", "1.2.10"));
```

Pre-releases (`2.0.0-beta.1`) sort **before** the final release (`2.0.0`) — you'll handle that in the exercise.

## Size and performance

Every Electron app carries ~100 MB of runtime, and each window is a Chromium renderer. Keep startup fast (lazy-load modules, avoid synchronous I/O in the main process), and consider alternatives such as Tauri (system webview + Rust) when size matters.

```quiz id=el-ship-q1 type=single skill=el-shipping
? Why is `"1.10.0" > "1.9.0"` false in JavaScript?
+ Strings are compared character by character, and "1" < "9" at the third character
- JavaScript cannot compare strings
- Because 1.10 equals 1.1
> Versions must be compared numerically, part by part.
```

```quiz id=el-ship-q2 type=truefalse skill=el-shipping
? On macOS, distributing an Electron app outside the App Store without signing and notarization leads Gatekeeper to block or warn about it.
= true
> Developer ID signing plus notarization is required for a smooth install.
```

```exercise
el-ex-semver
```

> [!SUMMARY]
> - Forge/electron-builder package apps per platform; `npm run make` builds installers.
> - Sign (and on macOS notarize) releases; auto-updates rely on signatures.
> - Compare semantic versions numerically; pre-releases come before releases.
