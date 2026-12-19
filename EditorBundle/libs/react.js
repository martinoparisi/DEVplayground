import React from 'react';
import ReactDOM from 'react-dom';
import { createRoot, hydrateRoot } from 'react-dom/client';
globalThis.React = React;
globalThis.ReactDOM = Object.assign({}, ReactDOM, { createRoot, hydrateRoot });
