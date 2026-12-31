---
id: ws-ex-chat-client
title: A chat page
kind: write
difficulty: intermediate
runtime: web
lesson: ws-browser
skills: ws-browser
---
## Description
Write `chat.js` for the page:

- connect to `PRACTICE_WS`; when open, enable the `#send` button (it starts disabled);
- submitting `#form` sends `{"type": "chat", "user": "me", "text": <input value>}` as JSON (ignore empty text) and clears `#text`;
- every incoming message that is JSON with `type === "chat"` is appended to `#messages` as `<li>user: text</li>` (use `textContent`, never `innerHTML`); everything else is ignored.

## Objective
Use the browser WebSocket API with a small JSON protocol.

## Starter
```html file=index.html
<!doctype html>
<html><head><meta charset="utf-8"></head>
<body>
  <ul id="messages"></ul>
  <form id="form"><input id="text"> <button id="send" disabled>Send</button></form>
  <script src="chat.js"></script>
</body></html>
```
```javascript file=chat.js
const socket = new WebSocket(PRACTICE_WS);
```

## Solution
```html file=index.html
<!doctype html>
<html><head><meta charset="utf-8"></head>
<body>
  <ul id="messages"></ul>
  <form id="form"><input id="text"> <button id="send" disabled>Send</button></form>
  <script src="chat.js"></script>
</body></html>
```
```javascript file=chat.js
const socket = new WebSocket(PRACTICE_WS);
const list = document.getElementById("messages");
const input = document.getElementById("text");

socket.addEventListener("open", () => { document.getElementById("send").disabled = false; });

socket.addEventListener("message", event => {
  let message;
  try { message = JSON.parse(event.data); } catch { return; }
  if (message?.type !== "chat") return;
  const li = document.createElement("li");
  li.textContent = `${message.user}: ${message.text}`;
  list.append(li);
});

document.getElementById("form").addEventListener("submit", event => {
  event.preventDefault();
  const text = input.value.trim();
  if (!text || socket.readyState !== WebSocket.OPEN) return;
  socket.send(JSON.stringify({ type: "chat", user: "me", text }));
  input.value = "";
});
```

## Explanation
The page only enables sending once the connection is open, renders messages safely with `textContent` (a chat message containing `<img onerror=…>` stays text), and filters by message type so other traffic (like the server's `joined` notices) is ignored.

## Hints
1. Enable the button in the `open` handler.
2. Parse incoming data in a try/catch and check `type === "chat"`.
3. In the submit handler: `preventDefault()`, send JSON, clear the input.

## Tests
```test name="Connects and enables sending"
new Promise(r => setTimeout(r, 300)).then(() => document.getElementById("send").disabled === false)
```
```test name="Shows chat messages from others, safely"
(async () => {
  const other = new WebSocket(PRACTICE_WS);
  await new Promise(r => other.addEventListener("open", r));
  other.send(JSON.stringify({ type: "chat", user: "ada", text: "<b>hi</b>" }));
  other.send(JSON.stringify({ type: "typing", user: "ada" }));
  await new Promise(r => setTimeout(r, 300));
  other.close();
  const items = [...document.querySelectorAll("#messages li")];
  return items.length === 1 && items[0].textContent === "ada: <b>hi</b>" && !items[0].querySelector("b");
})()
```
```test name="Sends from the form"
(async () => {
  const other = new WebSocket(PRACTICE_WS);
  const received = [];
  other.addEventListener("message", e => received.push(e.data));
  await new Promise(r => other.addEventListener("open", r));
  const input = document.getElementById("text");
  input.value = "  ping  ";
  document.getElementById("form").requestSubmit();
  await new Promise(r => setTimeout(r, 300));
  other.close();
  return input.value === "" && received.some(d => d === JSON.stringify({ type: "chat", user: "me", text: "ping" }));
})()
```
