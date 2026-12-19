## Autenticazione con i token

La maggior parte delle API autentica ogni richiesta con un **token** nell'header `Authorization`: `Authorization: Bearer <token>`. Il token si ottiene facendo login (o viene creato in una dashboard per l'accesso da server a server) e identifica chi sta chiamando. L'API di pratica ha un endpoint protetto che si aspetta il token `letmein`:

```javascript
const api = process.env.PRACTICE_API;

async function getSecret(token) {
  const headers = token ? { Authorization: `Bearer ${token}` } : {};
  const response = await fetch(`${api}/secure`, { headers });
  const body = await response.json();
  return `${response.status} ${response.headers.get("www-authenticate") ?? ""} ${body.secret ?? body.error}`.replace(/\s+/g, " ");
}

console.log(await getSecret());
console.log(await getSecret("wrong"));
console.log(await getSecret("letmein"));
```

- **401 Unauthorized** significa «chi sei?» — credenziali mancanti o non valide.
- **403 Forbidden** significa «so chi sei, e non puoi farlo».
- I token sono segreti: inviali solo su HTTPS, conservali lato server (variabili d'ambiente, gestori di segreti), mai in Git o nei bundle del front-end.
- I **JWT** sono token firmati che portano delle informazioni (id utente, scadenza); **OAuth 2** è lo standard per l'accesso delegato («Accedi con…», app di terze parti).

## CORS

I browser impediscono al JavaScript di un'origine (`https://app.example`) di leggere le risposte di un'altra origine (`https://api.example`) a meno che l'API non lo permetta con header **CORS** come `Access-Control-Allow-Origin`. CORS protegge gli utenti nei browser; *non* è autenticazione dell'API (server e script lo ignorano).

## Buone pratiche

- **Versiona** l'API (`/v1/…` o un header) così puoi farla evolvere senza rompere i client.
- **Limita la frequenza** dei client (429 Too Many Requests con `Retry-After`).
- **Documentala** con **OpenAPI**: una descrizione leggibile dalle macchine che genera documentazione, client e test:

```yaml
openapi: 3.1.0
info:
  title: Todo API
  version: 1.0.0
paths:
  /todos/{id}:
    get:
      summary: Get one todo
      parameters:
        - name: id
          in: path
          required: true
          schema:
            type: integer
      responses:
        "200":
          description: The todo
        "404":
          description: Not found
```

```quiz id=rest-auth-q1 type=single skill=rest-auth
? Un utente autenticato chiede la fattura di un altro cliente. Stato corretto?
+ 403 Forbidden
- 401 Unauthorized
- 404 Not Found non è mai accettabile
- 200 OK
> È autenticato ma non autorizzato (alcune API restituiscono 404 per non rivelare che la risorsa esiste).
```

```quiz id=rest-auth-q2 type=truefalse skill=rest-auth
? Configurare correttamente CORS basta a impedire a script non autorizzati di chiamare la tua API.
= false
> CORS viene fatto rispettare solo dai browser; le API hanno comunque bisogno di autenticazione e autorizzazione.
```

```exercise
rest-ex-auth
```

> [!SUMMARY]
> - Invia le credenziali come `Authorization: Bearer …`; 401 = non autenticato, 403 = non permesso.
> - Tieni i token segreti e lato server; CORS regola i browser, non la sicurezza.
> - Versiona, limita la frequenza e documenta (OpenAPI) le tue API.
