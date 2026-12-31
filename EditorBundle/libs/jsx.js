// Runs <script type="text/jsx"> (also text/babel, text/tsx) with Sucrase: JSX + TypeScript + ES imports, offline.
import { transform } from 'sucrase';

const modules = {
  react: () => globalThis.React,
  'react-dom': () => globalThis.ReactDOM,
  'react-dom/client': () => globalThis.ReactDOM,
  'react-native': () => globalThis.ReactNative,
  graphql: () => globalThis.graphql,
};

function require(name) {
  const lib = modules[name] && modules[name]();
  if (!lib) throw new Error('Module "' + name + '" is not available here. Load it with a <script src="dplib://…"> tag first.');
  return lib;
}

function compile(code, file) {
  return transform(code, {
    transforms: ['jsx', 'typescript', 'imports'],
    jsxRuntime: 'classic',
    production: true,
    filePath: file || 'inline.jsx',
  }).code;
}

function run(code, file) {
  const module = { exports: {} };
  new Function('require', 'exports', 'module', compile(code, file) + '\n//# sourceURL=' + (file || 'inline.jsx'))(require, module.exports, module);
  return module.exports;
}

function load(src) {
  return new Promise((resolve, reject) => {
    const xhr = new XMLHttpRequest();
    xhr.open('GET', src);
    xhr.onload = () => resolve(xhr.responseText);
    xhr.onerror = () => reject(new Error('Could not load ' + src));
    xhr.send();
  });
}

async function runAll() {
  const scripts = document.querySelectorAll('script[type="text/jsx"], script[type="text/babel"], script[type="text/tsx"]');
  for (const script of scripts) {
    const file = script.getAttribute('src') || 'inline.jsx';
    try {
      const code = script.getAttribute('src') ? await load(script.getAttribute('src')) : script.textContent;
      run(code, file);
    } catch (error) {
      console.error((error && error.message) || String(error));
    }
  }
  window.dispatchEvent(new Event('dp:jsx-ready'));
}

globalThis.require = require;
globalThis.DPJSX = { compile, run, ready: null };
globalThis.DPJSX.ready = new Promise((resolve) => window.addEventListener('dp:jsx-ready', resolve, { once: true }));
if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', runAll);
else runAll();
