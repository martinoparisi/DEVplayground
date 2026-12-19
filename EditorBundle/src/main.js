// Dev Playground code editor: CodeMirror 6 running inside a WKWebView.
// Swift → JS: window.DP.<method>(json)      JS → Swift: webkit.messageHandlers.editor.postMessage({...})
import { EditorState, Compartment } from "@codemirror/state";
import {
  EditorView, keymap, lineNumbers, highlightActiveLine, highlightActiveLineGutter, drawSelection,
  dropCursor, rectangularSelection, crosshairCursor, highlightSpecialChars,
} from "@codemirror/view";
import { defaultKeymap, history, historyKeymap, indentWithTab, indentSelection, selectAll } from "@codemirror/commands";
import { searchKeymap, highlightSelectionMatches, openSearchPanel } from "@codemirror/search";
import { autocompletion, completionKeymap, closeBrackets, closeBracketsKeymap, completeAnyWord, acceptCompletion } from "@codemirror/autocomplete";
import {
  foldGutter, foldKeymap, indentOnInput, bracketMatching, syntaxHighlighting, defaultHighlightStyle,
  HighlightStyle, indentUnit, StreamLanguage, LanguageSupport,
} from "@codemirror/language";
import { lintGutter, setDiagnostics, lintKeymap } from "@codemirror/lint";
import { tags as t } from "@lezer/highlight";
import { oneDark } from "@codemirror/theme-one-dark";
import { python } from "@codemirror/lang-python";
import { javascript } from "@codemirror/lang-javascript";
import { html } from "@codemirror/lang-html";
import { css } from "@codemirror/lang-css";
import { sql, SQLite } from "@codemirror/lang-sql";
import { cpp } from "@codemirror/lang-cpp";
import { java } from "@codemirror/lang-java";
import { rust } from "@codemirror/lang-rust";
import { php } from "@codemirror/lang-php";
import { go } from "@codemirror/lang-go";
import { markdown } from "@codemirror/lang-markdown";
import { json } from "@codemirror/lang-json";
import { yaml } from "@codemirror/lang-yaml";
import { shell } from "@codemirror/legacy-modes/mode/shell";
import { swift } from "@codemirror/legacy-modes/mode/swift";
import { kotlin, c as cLegacy } from "@codemirror/legacy-modes/mode/clike";
import { dockerFile } from "@codemirror/legacy-modes/mode/dockerfile";
import { gas } from "@codemirror/legacy-modes/mode/gas";

const post = (msg) => window.webkit?.messageHandlers?.editor?.postMessage(msg);

const config = { theme: "light", fontSize: 13, tabSize: 4, wrap: false, readOnly: false, lineNumbers: true };
let sqlSchema = {};

const legacy = (mode) => new LanguageSupport(StreamLanguage.define(mode), [StreamLanguage.define(mode).data.of({ autocomplete: completeAnyWord })]);

function languageSupport(name) {
  switch (name) {
    case "python": return python();
    case "javascript": return javascript();
    case "jsx": return javascript({ jsx: true });
    case "typescript": return javascript({ typescript: true });
    case "tsx": return javascript({ typescript: true, jsx: true });
    case "html": return html();
    case "css": return css();
    case "sql": return sql({ dialect: SQLite, schema: sqlSchema, upperCaseKeywords: true });
    case "c": return cpp();
    case "cpp": return cpp();
    case "java": return java();
    case "rust": return rust();
    case "php": return php();
    case "go": return go();
    case "markdown": return markdown();
    case "json": return json();
    case "yaml": return yaml();
    case "shell": return legacy(shell);
    case "swift": return legacy(swift);
    case "kotlin": return legacy(kotlin);
    case "dockerfile": return legacy(dockerFile);
    case "asm": return legacy(gas);
    default: return [];
  }
}

// --- Themes -----------------------------------------------------------------
const mono = '"SF Mono", ui-monospace, Menlo, Monaco, monospace';

const lightHighlight = HighlightStyle.define([
  { tag: [t.keyword, t.modifier, t.controlKeyword, t.operatorKeyword], color: "#9b2393", fontWeight: "600" },
  { tag: [t.string, t.special(t.string), t.regexp], color: "#c41a16" },
  { tag: [t.number, t.bool, t.null, t.atom], color: "#1c00cf" },
  { tag: [t.comment, t.lineComment, t.blockComment], color: "#707f8c", fontStyle: "italic" },
  { tag: [t.function(t.variableName), t.function(t.propertyName)], color: "#326d74" },
  { tag: [t.typeName, t.className, t.namespace], color: "#0b4f79" },
  { tag: [t.definition(t.variableName), t.definition(t.propertyName)], color: "#0f68a0" },
  { tag: [t.propertyName, t.attributeName], color: "#4b21b0" },
  { tag: [t.tagName], color: "#9b2393" },
  { tag: [t.meta, t.processingInstruction], color: "#643820" },
  { tag: t.invalid, color: "#ff0000" },
]);

const graphiteHighlight = HighlightStyle.define([
  { tag: [t.keyword, t.modifier, t.controlKeyword, t.operatorKeyword], color: "#ff7ab2", fontWeight: "600" },
  { tag: [t.string, t.special(t.string), t.regexp], color: "#ff8170" },
  { tag: [t.number, t.bool, t.null, t.atom], color: "#d9c97c" },
  { tag: [t.comment, t.lineComment, t.blockComment], color: "#7f8c98", fontStyle: "italic" },
  { tag: [t.function(t.variableName), t.function(t.propertyName)], color: "#67b7a4" },
  { tag: [t.typeName, t.className, t.namespace], color: "#5dd8ff" },
  { tag: [t.definition(t.variableName), t.definition(t.propertyName)], color: "#41a1c0" },
  { tag: [t.propertyName, t.attributeName], color: "#a167e6" },
  { tag: [t.tagName], color: "#ff7ab2" },
  { tag: [t.meta, t.processingInstruction], color: "#fd8f3f" },
]);

const chrome = (dark, bg, gutterBg, fg, gutterFg, activeLine, selection, accent) => EditorView.theme({
  "&": { height: "100%", backgroundColor: bg, color: fg },
  ".cm-scroller": { fontFamily: mono, lineHeight: "1.55" },
  ".cm-content": { caretColor: accent, padding: "8px 0" },
  ".cm-cursor, .cm-dropCursor": { borderLeftColor: accent, borderLeftWidth: "2px" },
  // Same selector as the base theme's focused rule, otherwise its fixed colour wins (#233 on dark: invisible).
  "&.cm-focused > .cm-scroller > .cm-selectionLayer .cm-selectionBackground, .cm-selectionBackground, .cm-content ::selection": { background: selection },
  ".cm-gutters": { backgroundColor: gutterBg, color: gutterFg, border: "none", paddingRight: "4px" },
  ".cm-activeLine": { backgroundColor: activeLine },
  ".cm-activeLineGutter": { backgroundColor: activeLine, color: fg },
  ".cm-panels": { backgroundColor: gutterBg, color: fg },
  ".cm-panels input, .cm-panels button": { fontSize: "12px" },
  ".cm-tooltip": { backgroundColor: gutterBg, border: dark ? "1px solid #3a3f47" : "1px solid #d7d9de", borderRadius: "6px" },
  ".cm-tooltip-autocomplete ul li[aria-selected]": { backgroundColor: accent, color: dark ? "#111" : "#fff" },
  ".cm-matchingBracket": { backgroundColor: dark ? "#3c5a54" : "#cfeee8", outline: "none" },
  ".cm-foldPlaceholder": { backgroundColor: "transparent", border: "none", color: gutterFg },
}, { dark });

const themes = {
  light: [chrome(false, "#ffffff", "#fafafa", "#1d1f23", "#a0a4ab", "#3c6e960d", "#b4d5f5", "#0e8f7e"), syntaxHighlighting(lightHighlight)],
  graphite: [chrome(true, "#1e2024", "#1e2024", "#e6e6e6", "#5d636b", "#ffffff09", "#3f5a78", "#3ccfb4"), syntaxHighlighting(graphiteHighlight)],
  onedark: [oneDark, EditorView.theme({ "&": { height: "100%" }, ".cm-scroller": { fontFamily: mono, lineHeight: "1.55" } }, { dark: true })],
  classic: [chrome(false, "#fffefa", "#f7f5ee", "#2b2b2b", "#a8a48f", "#7864280f", "#e6d8a8", "#b58900"), syntaxHighlighting(defaultHighlightStyle)],
};

// --- Editor state ------------------------------------------------------------
const language = new Compartment(), theme = new Compartment(), font = new Compartment(),
  readOnly = new Compartment(), wrap = new Compartment(), tabs = new Compartment(), gutters = new Compartment();

const docs = new Map(); // id → { state, language }
let currentID = null;
let suppress = false;

function fontTheme() { return EditorView.theme({ "&": { fontSize: `${config.fontSize}px` } }); }
function gutterExtensions() {
  return config.lineNumbers ? [lineNumbers(), foldGutter(), lintGutter(), highlightActiveLineGutter()] : [];
}

function makeState(text, lang) {
  return EditorState.create({
    doc: text,
    extensions: [
      gutters.of(gutterExtensions()),
      highlightSpecialChars(), history(), drawSelection(), dropCursor(),
      EditorState.allowMultipleSelections.of(true), indentOnInput(), bracketMatching(), closeBrackets(),
      autocompletion(), rectangularSelection(), crosshairCursor(), highlightActiveLine(), highlightSelectionMatches(),
      keymap.of([
        { key: "Mod-Enter", run: () => { post({ type: "run" }); return true; } },
        { key: "Mod-s", run: () => { flushChange(); post({ type: "save" }); return true; } },
        { key: "Shift-Alt-f", run: (v) => { formatDocument(v); return true; } },
        ...closeBracketsKeymap, ...defaultKeymap, ...searchKeymap, ...historyKeymap, ...foldKeymap,
        // Tab accepts an open completion; without one acceptCompletion returns false and Tab indents.
        ...completionKeymap, ...lintKeymap, { key: "Tab", run: acceptCompletion }, indentWithTab,
      ]),
      language.of(languageSupport(lang)),
      theme.of(themes[config.theme] || themes.light),
      font.of(fontTheme()),
      readOnly.of(EditorState.readOnly.of(config.readOnly)),
      wrap.of(config.wrap ? EditorView.lineWrapping : []),
      tabs.of(indentUnit.of(" ".repeat(config.tabSize))),
      EditorState.tabSize.of(config.tabSize),
      EditorView.updateListener.of((u) => {
        if (u.docChanged && !suppress) flushChange();
        if (u.selectionSet) {
          const head = u.state.selection.main.head;
          const line = u.state.doc.lineAt(head);
          post({ type: "cursor", line: line.number, column: head - line.from + 1 });
        }
      }),
    ],
  });
}

// Every edit is posted immediately so Run always sees the latest text.
function flushChange() {
  if (currentID !== null) post({ type: "change", id: currentID, text: view.state.doc.toString() });
}

function reconfigure() {
  view.dispatch({
    effects: [
      theme.reconfigure(themes[config.theme] || themes.light),
      font.reconfigure(fontTheme()),
      readOnly.reconfigure(EditorState.readOnly.of(config.readOnly)),
      wrap.reconfigure(config.wrap ? EditorView.lineWrapping : []),
      tabs.reconfigure(indentUnit.of(" ".repeat(config.tabSize))),
      gutters.reconfigure(gutterExtensions()),
    ],
  });
  document.body.dataset.theme = config.theme;
}

function formatAll(v) {
  const sel = v.state.selection;
  selectAll(v);
  indentSelection(v);
  v.dispatch({ selection: sel.main.head <= v.state.doc.length ? sel : undefined });
}

const PRETTIER_LANGUAGES = new Set(["javascript", "jsx", "typescript", "tsx", "css", "html", "json", "markdown", "yaml", "graphql", "sql"]);
let formatterLoading = null;

function loadFormatter() {
  if (window.DPFormat) return Promise.resolve();
  if (!formatterLoading) {
    formatterLoading = new Promise((resolve, reject) => {
      const script = document.createElement("script");
      script.src = "formatter.js";
      script.onload = resolve;
      script.onerror = () => { formatterLoading = null; reject(new Error("The formatter could not be loaded.")); };
      document.head.appendChild(script);
    });
  }
  return formatterLoading;
}

function replaceDocument(v, text) {
  if (text === v.state.doc.toString()) return;
  const head = Math.min(v.state.selection.main.head, text.length);
  v.dispatch({ changes: { from: 0, to: v.state.doc.length, insert: text }, selection: { anchor: head } });
}

// Prettier/sql-formatter run here; other languages are formatted by Swift with installed tools (clang-format, swift-format…).
async function formatDocument(v) {
  const entry = docs.get(currentID);
  const lang = entry ? entry.language : "plaintext";
  const text = v.state.doc.toString();
  if (PRETTIER_LANGUAGES.has(lang)) {
    try {
      await loadFormatter();
      replaceDocument(v, await window.DPFormat.format(text, lang, config.tabSize));
      post({ type: "formatResult", message: null });
    } catch (error) {
      post({ type: "formatResult", message: String((error && error.message) || error).split("\n")[0] });
    }
  } else {
    post({ type: "formatRequest", id: currentID, language: lang, text });
  }
}

const view = new EditorView({ state: makeState("", "plaintext"), parent: document.getElementById("editor") });

window.DP = {
  configure(options) {
    Object.assign(config, options);
    reconfigure();
  },
  open({ id, text, language: lang }) {
    if (currentID !== null && docs.has(currentID)) {
      flushChange();
      docs.get(currentID).state = view.state;
    }
    let entry = docs.get(id);
    if (!entry || entry.language !== lang) {
      entry = { state: makeState(text, lang), language: lang };
      docs.set(id, entry);
    }
    currentID = id;
    suppress = true;
    view.setState(entry.state);
    reconfigure();
    if (view.state.doc.toString() !== text) {
      view.dispatch({ changes: { from: 0, to: view.state.doc.length, insert: text } });
    }
    suppress = false;
  },
  setText({ id, text }) {
    if (id === currentID) {
      if (view.state.doc.toString() === text) return;
      suppress = true;
      view.dispatch({ changes: { from: 0, to: view.state.doc.length, insert: text } });
      suppress = false;
    } else if (docs.has(id)) {
      const entry = docs.get(id);
      entry.state = makeState(text, entry.language);
    }
  },
  close({ id }) { docs.delete(id); },
  setDiagnostics({ id, items }) {
    if (id !== currentID) return;
    const doc = view.state.doc;
    const diagnostics = items.filter((d) => d.line >= 1 && d.line <= doc.lines).map((d) => {
      const line = doc.line(d.line);
      const from = d.column ? Math.min(line.from + d.column - 1, line.to) : line.from;
      return { from, to: d.column ? Math.min(from + 1, line.to) || line.to : line.to, severity: d.severity, message: d.message };
    });
    view.dispatch(setDiagnostics(view.state, diagnostics));
  },
  setSQLSchema({ schema }) {
    sqlSchema = schema || {};
    const entry = docs.get(currentID);
    if (entry && entry.language === "sql") view.dispatch({ effects: language.reconfigure(languageSupport("sql")) });
  },
  focus() { view.focus(); },
  find() { view.focus(); openSearchPanel(view); },
  format() { formatDocument(view); },
  reindent() { formatAll(view); },
  applyFormatted({ id, text }) { if (id === currentID) replaceDocument(view, text); },
  insert({ text }) { view.dispatch(view.state.replaceSelection(text)); view.focus(); },
  goToLine({ line }) {
    const l = view.state.doc.line(Math.max(1, Math.min(line, view.state.doc.lines)));
    view.dispatch({ selection: { anchor: l.from }, scrollIntoView: true });
    view.focus();
  },
};

post({ type: "ready" });
