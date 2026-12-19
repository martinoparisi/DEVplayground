---
id: go-proj-shortener-2
title: "Accorciatore di URL 2/3: un'API JSON"
---
## Description
Metti lo store dietro HTTP con `net/http`. Prima aggiungi questo helper al tuo file — i test lo usano per chiamare i tuoi gestori nello stesso processo, senza rete:

```go
// request sends one request to h and returns the recorded response (used by the tests).
func request(h http.Handler, method, target, body string) *httptest.ResponseRecorder {
	rec := httptest.NewRecorder()
	h.ServeHTTP(rec, httptest.NewRequest(method, target, strings.NewReader(body)))
	return rec
}
```

Poi scrivi `NewServer(store *Store) *Server`, dove `Server` implementa `http.Handler`:

- `POST /shorten` con un corpo come `{"url": "https://go.dev"}` risponde `201` e `{"code":"g8","url":"https://go.dev"}`;
- `GET /{code}` reindirizza con `302 Found` all'URL;
- anche gli errori sono JSON: `400 {"error":"invalid JSON"}`, `400 {"error":"invalid URL"}`, `404 {"error":"not found"}`;
- ogni risposta JSON ha `Content-Type: application/json`.

## Objective
Esporre uno store come API HTTP JSON con i codici di stato corretti.

## Explanation
Gli schemi di Go 1.22 come `"GET /{code}"` instradano per metodo e catturano segmenti del percorso, letti con `r.PathValue`. I gestori si limitano a tradurre tra HTTP e lo store; il codice di stato viene scelto in base all'errore con `errors.Is`. `httptest` esegue il gestore esattamente come farebbe un server, il che rende facile testare il codice HTTP.

## Hints
1. `s.mux.HandleFunc("POST /shorten", s.shorten)` e `s.mux.HandleFunc("GET /{code}", s.redirect)`; `ServeHTTP` delega al mux.
2. Un helper `writeJSON(w, status, v)`: imposta l'header, poi `w.WriteHeader(status)`, poi `json.NewEncoder(w).Encode(v)`.
3. `http.Redirect(w, r, url, http.StatusFound)` scrive il reindirizzamento.

## Test names
- Accorciare via HTTP
- Reindirizzamento
- Errori JSON
