// Lazy-loaded by the editor: Prettier (JS/TS/JSX/CSS/HTML/JSON/Markdown/YAML/GraphQL) and sql-formatter.
import * as prettier from 'prettier/standalone';
import babel from 'prettier/plugins/babel';
import estree from 'prettier/plugins/estree';
import typescript from 'prettier/plugins/typescript';
import postcss from 'prettier/plugins/postcss';
import html from 'prettier/plugins/html';
import markdown from 'prettier/plugins/markdown';
import yaml from 'prettier/plugins/yaml';
import graphql from 'prettier/plugins/graphql';
import { format as formatSQL } from 'sql-formatter';

const parsers = {
  javascript: 'babel', jsx: 'babel', typescript: 'typescript', tsx: 'typescript',
  css: 'css', html: 'html', json: 'json', markdown: 'markdown', yaml: 'yaml', graphql: 'graphql',
};

window.DPFormat = {
  supports(language) { return language in parsers || language === 'sql'; },
  async format(text, language, tabWidth) {
    if (language === 'sql') return formatSQL(text, { language: 'sqlite', tabWidth, keywordCase: 'upper' });
    return prettier.format(text, {
      parser: parsers[language], tabWidth, plugins: [babel, estree, typescript, postcss, html, markdown, yaml, graphql],
    });
  },
};
