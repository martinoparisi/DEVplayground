## Gli errori fanno parte dell'API

I client devono sapere **che cosa** è andato storto e di **chi** è la colpa. Usa il codice di stato giusto e un corpo d'errore JSON coerente:

```json norun
{ "error": "“title” must be a non-empty string.", "field": "title" }
```

- `400 Bad Request`: richiesta malformata (JSON non valido, content type sbagliato).
- `422 Unprocessable Content`: dati ben formati ma non validi (campo mancante, tipo sbagliato).
- `404 Not Found`, `405 Method Not Allowed`, `409 Conflict` (per esempio un'email duplicata).
- `5xx`: il server ha fallito — i client possono riprovare più tardi.

```javascript
const api = process.env.PRACTICE_API;

async function request(method, path, body) {
  const response = await fetch(api + path, {
    method,
    headers: body ? { "Content-Type": "application/json" } : {},
    body: body === undefined ? undefined : typeof body === "string" ? body : JSON.stringify(body),
  });
  const data = response.status === 204 ? null : await response.json();
  if (!response.ok) return `${response.status} ✗ ${data.error}`;
  return `${response.status} ✓ ${JSON.stringify(data).slice(0, 60)}`;
}

console.log(await request("POST", "/todos", { title: "", userId: 1 }));
console.log(await request("POST", "/todos", "{not json"));
console.log(await request("POST", "/todos", { title: "Valid", userId: 1, priority: "high" }));
console.log(await request("DELETE", "/todos"));
console.log(await request("GET", "/todos/abc"));
```

## PUT contro PATCH

- `PUT /todos/3` con `{"title": "New", "userId": 1}` **sostituisce** la risorsa: i campi omessi tornano ai valori predefiniti.
- `PATCH /todos/3` con `{"completed": true}` cambia **solo** i campi inviati.

```python
import json
import os
import urllib.request

api = os.environ["PRACTICE_API"]

def send(method, path, body=None):
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(api + path, data=data, method=method, headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req) as response:
        return json.load(response)

print(send("PATCH", "/todos/4", {"completed": True}))
print(send("PUT", "/todos/4", {"title": "Replaced", "userId": 3}))
```

## Idempotenza e nuovi tentativi

Un'operazione è **idempotente** se farla due volte ha lo stesso effetto di farla una volta. GET, PUT e DELETE sono idempotenti; POST no (due POST creano due risorse). Per questo i client possono riprovare in sicurezza un PUT andato in timeout, ma riprovare un POST può creare duplicati — API come quelle dei fornitori di pagamenti accettano un header `Idempotency-Key` per rendere sicuri i nuovi tentativi di POST.

Riprova solo sugli errori che possono essere temporanei (guasti di rete, 429, 502/503/504), con un backoff esponenziale, e mai sugli errori di validazione 4xx.

```quiz id=rest-err-q1 type=single skill=rest-errors
? Un client invia `{"price": "free"}` dove serve un numero. Risposta migliore?
+ 422 con un errore JSON che indica il campo
- 500 Internal Server Error
- 200 con l'elemento salvato comunque
- 404 Not Found
> La richiesta è JSON ben formato ma semanticamente non valido.
```

```quiz id=rest-err-q2 type=multiple skill=rest-errors
? Quali richieste si possono riprovare automaticamente in sicurezza dopo un timeout?
+ `GET /orders/9`
+ `PUT /orders/9` con l'ordine completo
+ `DELETE /orders/9`
- `POST /orders` senza chiave di idempotenza
> I metodi idempotenti producono lo stesso stato finale indipendentemente da quante volte vengono eseguiti.
```

```exercise
rest-ex-crud
```

> [!SUMMARY]
> - Scegli codici di stato precisi e restituisci corpi d'errore JSON coerenti.
> - PUT sostituisce, PATCH modifica; valida entrambi.
> - GET/PUT/DELETE sono idempotenti e si possono riprovare; proteggi i nuovi tentativi di POST con chiavi di idempotenza.
