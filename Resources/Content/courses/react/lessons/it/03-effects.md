## Effetti collaterali

Il render deve essere **puro**: con le stesse props e lo stesso stato, un componente restituisce lo stesso JSX e non fa nient'altro. Il lavoro che va verso l'esterno — scaricare dati, timer, sottoscrizioni, cambiare `document.title` — va in `useEffect`, che viene eseguito **dopo** che React ha aggiornato lo schermo.

```js norun
useEffect(() => {
  // effect
  return () => { /* cleanup */ };
}, [dependencies]);
```

- `[]` — esegui una volta dopo il primo render (e pulisci quando il componente sparisce).
- `[userId]` — esegui di nuovo ogni volta che `userId` cambia (dopo aver pulito l'esecuzione precedente).
- Nessun array — esegui dopo ogni render (raramente è ciò che vuoi).

## Scaricare dati

Questo esempio carica gli utenti dalla **API di pratica** di Dev Playground (un server locale; il suo indirizzo è in `PRACTICE_API`). Nota i tre stati di ogni richiesta: caricamento, errore, successo.

```html
<div id="root"></div>
<script src="dplib://react.js"></script>
<script src="dplib://jsx.js"></script>
<script type="text/jsx">
  import { useEffect, useState } from "react";
  import { createRoot } from "react-dom/client";

  function UserTodos({ userId }) {
    const [todos, setTodos] = useState([]);
    const [status, setStatus] = useState("loading");

    useEffect(() => {
      let ignore = false;                     // protects against out-of-order responses
      setStatus("loading");
      fetch(`${PRACTICE_API}/users/${userId}/todos`)
        .then(response => {
          if (!response.ok) throw new Error(`HTTP ${response.status}`);
          return response.json();
        })
        .then(data => { if (!ignore) { setTodos(data); setStatus("ready"); } })
        .catch(error => { if (!ignore) setStatus(error.message); });
      return () => { ignore = true; };        // cleanup when userId changes
    }, [userId]);

    if (status === "loading") return <p>Loading…</p>;
    if (status !== "ready") return <p role="alert">Error: {status}</p>;
    return <ul>{todos.map(t => <li key={t.id}>{t.completed ? "✅" : "⬜️"} {t.title}</li>)}</ul>;
  }

  function App() {
    const [userId, setUserId] = useState(1);
    return (
      <>
        <label>User <select value={userId} onChange={e => setUserId(Number(e.target.value))}>
          {[1, 2, 3, 4, 5].map(id => <option key={id} value={id}>{id}</option>)}
        </select></label>
        <UserTodos userId={userId} />
      </>
    );
  }

  createRoot(document.getElementById("root")).render(<App />);
</script>
```

Il flag `ignore` è importante: se l'utente passa velocemente dall'utente 1 all'utente 2, la risposta per l'utente 1 potrebbe arrivare per ultima e sovrascrivere i dati corretti.

## Timer e sottoscrizioni

Tutto ciò che avvii in un effetto devi fermarlo nella sua pulizia, altrimenti continua a girare dopo che il componente non c'è più:

```js norun
useEffect(() => {
  const id = setInterval(() => setSeconds(s => s + 1), 1000);
  return () => clearInterval(id);
}, []);
```

> [!TIP] Forse non ti serve un effetto
> Calcolare un valore dalle props o dallo stato (filtrare una lista, formattare una data) non è un effetto — fallo durante il render.

```quiz id=react-eff-q1 type=single skill=react-effects
? Un effetto con dipendenze `[query]` viene eseguito…
+ dopo il primo render e di nuovo dopo ogni render in cui `query` è cambiato
- solo una volta
- prima di ogni render
- ogni volta che cambia uno stato qualsiasi
> L'array delle dipendenze elenca i valori che l'effetto legge; viene rieseguito quando cambiano.
```

```quiz id=react-eff-q2 type=truefalse skill=react-effects
? Un `setInterval` avviato in un effetto va cancellato nella funzione di pulizia dell'effetto.
= true
> Altrimenti l'intervallo continua a scattare dopo che il componente è stato smontato.
```

```exercise
react-ex-user-list
```

> [!SUMMARY]
> - Mantieni puro il render; metti gli effetti collaterali in `useEffect`.
> - L'array delle dipendenze controlla quando gli effetti vengono rieseguiti; la funzione restituita fa pulizia.
> - Gestisci gli stati di caricamento, errore e successo, e ignora le risposte superate.
