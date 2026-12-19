---
id: go-proj-shortener-2
title: "URL shortener 2/3: a JSON API"
kind: project
difficulty: intermediate
runtime: go
project: go-proj-shortener
skills: go-project, go-types
---
## Description
Put the store behind HTTP with `net/http`. First add this helper to your file — the tests use it to call your handlers in-process, without a network:

```go
// request sends one request to h and returns the recorded response (used by the tests).
func request(h http.Handler, method, target, body string) *httptest.ResponseRecorder {
	rec := httptest.NewRecorder()
	h.ServeHTTP(rec, httptest.NewRequest(method, target, strings.NewReader(body)))
	return rec
}
```

Then write `NewServer(store *Store) *Server`, where `Server` implements `http.Handler`:

- `POST /shorten` with a body like `{"url": "https://go.dev"}` answers `201` and `{"code":"g8","url":"https://go.dev"}`;
- `GET /{code}` redirects with `302 Found` to the URL;
- errors are JSON too: `400 {"error":"invalid JSON"}`, `400 {"error":"invalid URL"}`, `404 {"error":"not found"}`;
- every JSON response has `Content-Type: application/json`.

## Objective
Expose a store as a JSON HTTP API with correct status codes.

## Starter
```go file=main.go
package main

import (
	"errors"
	"fmt"
	"net/http"
	"net/http/httptest"
	"strings"
)

var (
	ErrInvalidURL = errors.New("invalid URL")
	ErrNotFound   = errors.New("not found")
)

const alphabet = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"

// Encode writes n in base 62 using alphabet (0 → "0").
func Encode(n int) string {
	if n == 0 {
		return "0"
	}
	var out []byte
	for n > 0 {
		out = append([]byte{alphabet[n%62]}, out...)
		n /= 62
	}
	return string(out)
}

type Link struct {
	Code   string `json:"code"`
	URL    string `json:"url"`
	Visits int    `json:"visits"`
}

type Store struct {
	links  map[string]*Link
	byURL  map[string]string
	next   int
}

func NewStore() *Store {
	return &Store{links: map[string]*Link{}, byURL: map[string]string{}, next: 1000}
}

func validURL(url string) bool {
	for _, scheme := range []string{"http://", "https://"} {
		if strings.HasPrefix(url, scheme) && len(url) > len(scheme) {
			return true
		}
	}
	return false
}

// Shorten returns the code for url, creating one if needed.
func (s *Store) Shorten(url string) (string, error) {
	if !validURL(url) {
		return "", fmt.Errorf("%w: %q", ErrInvalidURL, url)
	}
	if code, ok := s.byURL[url]; ok {
		return code, nil
	}
	code := Encode(s.next)
	s.next++
	s.links[code] = &Link{Code: code, URL: url}
	s.byURL[url] = code
	return code, nil
}

// Resolve returns the URL for code and counts a visit.
func (s *Store) Resolve(code string) (string, error) {
	link, ok := s.links[code]
	if !ok {
		return "", ErrNotFound
	}
	link.Visits++
	return link.URL, nil
}

// request sends one request to h and returns the recorded response (used by the tests).
func request(h http.Handler, method, target, body string) *httptest.ResponseRecorder {
	rec := httptest.NewRecorder()
	h.ServeHTTP(rec, httptest.NewRequest(method, target, strings.NewReader(body)))
	return rec
}
```

## Solution
```go file=main.go
package main

import (
	"encoding/json"
	"errors"
	"fmt"
	"net/http"
	"net/http/httptest"
	"strings"
)

var (
	ErrInvalidURL = errors.New("invalid URL")
	ErrNotFound   = errors.New("not found")
)

const alphabet = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"

// Encode writes n in base 62 using alphabet (0 → "0").
func Encode(n int) string {
	if n == 0 {
		return "0"
	}
	var out []byte
	for n > 0 {
		out = append([]byte{alphabet[n%62]}, out...)
		n /= 62
	}
	return string(out)
}

type Link struct {
	Code   string `json:"code"`
	URL    string `json:"url"`
	Visits int    `json:"visits"`
}

type Store struct {
	links  map[string]*Link
	byURL  map[string]string
	next   int
}

func NewStore() *Store {
	return &Store{links: map[string]*Link{}, byURL: map[string]string{}, next: 1000}
}

func validURL(url string) bool {
	for _, scheme := range []string{"http://", "https://"} {
		if strings.HasPrefix(url, scheme) && len(url) > len(scheme) {
			return true
		}
	}
	return false
}

// Shorten returns the code for url, creating one if needed.
func (s *Store) Shorten(url string) (string, error) {
	if !validURL(url) {
		return "", fmt.Errorf("%w: %q", ErrInvalidURL, url)
	}
	if code, ok := s.byURL[url]; ok {
		return code, nil
	}
	code := Encode(s.next)
	s.next++
	s.links[code] = &Link{Code: code, URL: url}
	s.byURL[url] = code
	return code, nil
}

// Resolve returns the URL for code and counts a visit.
func (s *Store) Resolve(code string) (string, error) {
	link, ok := s.links[code]
	if !ok {
		return "", ErrNotFound
	}
	link.Visits++
	return link.URL, nil
}

type Server struct {
	store *Store
	mux   *http.ServeMux
}

func NewServer(store *Store) *Server {
	s := &Server{store: store, mux: http.NewServeMux()}
	s.mux.HandleFunc("POST /shorten", s.shorten)
	s.mux.HandleFunc("GET /{code}", s.redirect)
	return s
}

func (s *Server) ServeHTTP(w http.ResponseWriter, r *http.Request) { s.mux.ServeHTTP(w, r) }

func writeJSON(w http.ResponseWriter, status int, v any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	json.NewEncoder(w).Encode(v)
}

func writeError(w http.ResponseWriter, status int, message string) {
	writeJSON(w, status, map[string]string{"error": message})
}

func (s *Server) shorten(w http.ResponseWriter, r *http.Request) {
	var body struct {
		URL string `json:"url"`
	}
	if err := json.NewDecoder(r.Body).Decode(&body); err != nil {
		writeError(w, http.StatusBadRequest, "invalid JSON")
		return
	}
	code, err := s.store.Shorten(body.URL)
	if errors.Is(err, ErrInvalidURL) {
		writeError(w, http.StatusBadRequest, "invalid URL")
		return
	}
	writeJSON(w, http.StatusCreated, map[string]string{"code": code, "url": body.URL})
}

func (s *Server) redirect(w http.ResponseWriter, r *http.Request) {
	url, err := s.store.Resolve(r.PathValue("code"))
	if err != nil {
		writeError(w, http.StatusNotFound, "not found")
		return
	}
	http.Redirect(w, r, url, http.StatusFound)
}

// request sends one request to h and returns the recorded response (used by the tests).
func request(h http.Handler, method, target, body string) *httptest.ResponseRecorder {
	rec := httptest.NewRecorder()
	h.ServeHTTP(rec, httptest.NewRequest(method, target, strings.NewReader(body)))
	return rec
}
```

## Explanation
Go 1.22 patterns like `"GET /{code}"` route by method and capture path segments, read with `r.PathValue`. The handlers only translate between HTTP and the store; the status code is chosen from the error with `errors.Is`. `httptest` runs the handler exactly as a server would, which makes HTTP code easy to test.

## Hints
1. `s.mux.HandleFunc("POST /shorten", s.shorten)` and `s.mux.HandleFunc("GET /{code}", s.redirect)`; `ServeHTTP` delegates to the mux.
2. A `writeJSON(w, status, v)` helper: set the header, then `w.WriteHeader(status)`, then `json.NewEncoder(w).Encode(v)`.
3. `http.Redirect(w, r, url, http.StatusFound)` writes the redirect.

## Tests
```test name="Shorten over HTTP"
@@append
func main() {
	srv := NewServer(NewStore())
	r := request(srv, "POST", "/shorten", `{"url": "https://go.dev"}`)
	fmt.Println(r.Code, r.Header().Get("Content-Type"), strings.TrimSpace(r.Body.String()))
}
@@expect
201 application/json {"code":"g8","url":"https://go.dev"}
```
```test name="Redirect"
@@append
func main() {
	srv := NewServer(NewStore())
	request(srv, "POST", "/shorten", `{"url": "https://go.dev/doc"}`)
	r := request(srv, "GET", "/g8", "")
	fmt.Println(r.Code, r.Header().Get("Location"))
}
@@expect
302 https://go.dev/doc
```
```test name="JSON errors"
@@append
func main() {
	srv := NewServer(NewStore())
	for _, r := range []*httptest.ResponseRecorder{
		request(srv, "POST", "/shorten", `{"url": `),
		request(srv, "POST", "/shorten", `{"url": "mailto:me@example.com"}`),
		request(srv, "GET", "/zzz", ""),
	} {
		fmt.Println(r.Code, strings.TrimSpace(r.Body.String()))
	}
}
@@expect
400 {"error":"invalid JSON"}
400 {"error":"invalid URL"}
404 {"error":"not found"}
```
