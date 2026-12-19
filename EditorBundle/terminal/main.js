// xterm.js front end for Dev Playground's sandboxed terminal (WKWebView ↔ Swift bridge).
import { Terminal } from '@xterm/xterm';
import { FitAddon } from '@xterm/addon-fit';
import '@xterm/xterm/css/xterm.css';

const themes = {
  light: { background: '#ffffff', foreground: '#1f2328', cursor: '#0f766e', selectionBackground: '#b6e3dc' },
  dark: { background: '#1e2024', foreground: '#d6d9de', cursor: '#5eead4', selectionBackground: '#2f4f4b' },
};

const term = new Terminal({
  fontFamily: 'SF Mono, Menlo, monospace',
  fontSize: 13,
  cursorBlink: true,
  scrollback: 5000,
  allowProposedApi: false,
  theme: themes.light,
  macOptionIsMeta: true,
});
const fit = new FitAddon();
term.loadAddon(fit);
term.open(document.getElementById('terminal'));

const post = (message) => window.webkit?.messageHandlers?.terminal?.postMessage(message);
const sendSize = () => { try { fit.fit(); } catch (e) {} post({ type: 'resize', cols: term.cols, rows: term.rows }); };

term.onData((data) => post({ type: 'input', data }));
new ResizeObserver(sendSize).observe(document.getElementById('terminal'));

window.DPTerm = {
  write(base64) {
    const bytes = Uint8Array.from(atob(base64), (c) => c.charCodeAt(0));
    term.write(bytes);
  },
  configure({ dark, fontSize }) {
    term.options.theme = dark ? themes.dark : themes.light;
    document.body.style.background = term.options.theme.background;
    if (fontSize) term.options.fontSize = fontSize;
    sendSize();
  },
  focus() { term.focus(); },
  clear() { term.clear(); },
};

sendSize();
post({ type: 'ready', cols: term.cols, rows: term.rows });
