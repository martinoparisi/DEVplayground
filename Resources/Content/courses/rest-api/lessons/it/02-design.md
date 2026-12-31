## Risorse e URL

Le buone API REST usano dei **sostantivi** negli URL e lasciano che sia il **metodo** a dire cosa succede:

| Richiesta | Significato |
|---------|---------|
| `GET /posts` | elenca i post |
| `POST /posts` | crea un post |
| `GET /posts/7` | legge il post 7 |
| `PATCH /posts/7` | aggiorna alcuni campi del post 7 |
| `DELETE /posts/7` | cancella il post 7 |
| `GET /posts/7/comments` | i commenti che appartengono al post 7 |

Evita i verbi negli URL (`/getPosts`, `/deletePost?id=7`) e mantieni coerenti i nomi: collezioni al plurale, minuscole, trattini.

## Parametri di query: filtrare, ordinare, paginare

Le collezioni possono essere grandi, quindi i client le restringono con i **parametri di query**. L'API di pratica segue una convenzione comune:

```python
import json
import os
import urllib.request

api = os.environ["PRACTICE_API"]

def get(path):
    with urllib.request.urlopen(api + path) as response:
        return response.status, dict(response.headers), json.load(response)

status, headers, done = get("/todos?completed=true")
print(status, len(done), "completed todos")

_, headers, page = get("/todos?_sort=title&_order=asc&_limit=3&_page=2")
print("page 2:", [t["title"] for t in page], "of", headers["X-Total-Count"], "todos")

_, _, comments = get("/posts/1/comments")
print("post 1 has", len(comments), "comments")

_, _, found = get("/users?q=london")
print("search 'london':", [u["name"] for u in found])
```

- Filtri: `?completed=true&userId=2`.
- Ordinamento: `?_sort=title&_order=desc`.
- Paginazione: `?_limit=10&_page=3`, con il totale in un header (`X-Total-Count`) o in un involucro (`{"data": [...], "total": 120}`). La paginazione a cursore (`?after=abc123`) scala meglio per insiemi di dati enormi o che cambiano.

## Rappresentazioni

Le risposte sono documenti JSON con nomi di campo coerenti (`camelCase` o `snake_case`, ma uno solo dei due), date ISO-8601 (`2026-11-22T10:15:00Z`) e id come stringhe o interi — anche qui, in modo coerente. Le risorse collegate si collegano tramite id (`"userId": 2`) o tramite URL.

```quiz id=rest-design-q1 type=single skill=rest-design
? Qual è il modo più RESTful di cancellare l'ordine 15?
+ `DELETE /orders/15`
- `POST /deleteOrder?id=15`
- `GET /orders/15/delete`
- `PUT /orders/delete/15`
> L'URL identifica la risorsa; il metodo esprime l'azione.
```

```quiz id=rest-design-q2 type=single skill=rest-design
? Un endpoint restituisce 10 elementi per pagina e l'header `X-Total-Count: 47`. Quante pagine ci sono?
+ 5
- 4
- 47
- 10
> ⌈47 / 10⌉ = 5 (l'ultima pagina ha 7 elementi).
```

```exercise
rest-ex-pagination
```

> [!SUMMARY]
> - Gli URL danno un nome alle risorse (sostantivi plurali); i metodi esprimono le azioni; annida per indicare l'appartenenza.
> - I parametri di query filtrano, ordinano e paginano le collezioni.
> - Mantieni coerenti le rappresentazioni: maiuscole/minuscole, date, id, totali.
