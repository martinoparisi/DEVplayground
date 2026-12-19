// Builds the offline web libraries served to previews as dplib://<name>.js (see WebLibraries.swift).
import { build } from 'esbuild';
import { copyFileSync, mkdirSync } from 'node:fs';

const out = '../Resources/WebLibs';
mkdirSync(out, { recursive: true });

// react-native-web must use the React already on the page, not a second copy.
const globals = {
  name: 'globals',
  setup(b) {
    const map = { react: 'React', 'react-dom': 'ReactDOM', 'react-dom/client': 'ReactDOM' };
    b.onResolve({ filter: /^react(-dom(\/client)?)?$/ }, (args) =>
      args.importer.includes('/libs/react.js') ? undefined : { path: args.path, namespace: 'global' });
    b.onLoad({ filter: /.*/, namespace: 'global' }, (args) => ({ contents: `module.exports = globalThis.${map[args.path]};` }));
  },
};

const common = { bundle: true, minify: true, format: 'iife', target: 'safari16', define: { 'process.env.NODE_ENV': '"production"' }, legalComments: 'none' };
await build({ ...common, entryPoints: ['libs/react.js'], outfile: `${out}/react.js` });
await build({ ...common, entryPoints: ['libs/react-native.js'], outfile: `${out}/react-native.js`, plugins: [globals] });
await build({ ...common, entryPoints: ['libs/graphql.js'], outfile: `${out}/graphql.js` });
await build({ ...common, entryPoints: ['libs/jsx.js'], outfile: `${out}/jsx.js` });
copyFileSync('node_modules/@tailwindcss/browser/dist/index.global.js', `${out}/tailwind.js`);
console.log('web libraries built');
