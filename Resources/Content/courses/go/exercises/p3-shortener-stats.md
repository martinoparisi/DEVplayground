---
id: go-proj-shortener-3
title: "URL shortener 3/3: statistics and concurrency"
kind: project
difficulty: advanced
runtime: go
project: go-proj-shortener
skills: go-project, go-concurrency
---
## Description
A real server handles requests concurrently, so the store must be safe to use from many goroutines.

- Protect every access to the store's maps and counters with a `sync.Mutex`.
- Add `func (s *Store) Stats(code string) (Link, error)` that returns a **copy** of the link (or `ErrNotFound`).
- Add `GET /stats/{code}`: `200` with `{"code":"g8","url":"https://go.dev","visits":2}`, or `404 {"error":"not found"}`. Give `Link` JSON tags `code`, `url`, `visits`.

## Objective
Make shared state safe for concurrent requests.

## Starter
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
	"sync"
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
	mu     sync.Mutex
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
	s.mu.Lock()
	defer s.mu.Unlock()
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
	s.mu.Lock()
	defer s.mu.Unlock()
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
	s.mux.HandleFunc("GET /stats/{code}", s.stats)
	return s
}

func (s *Server) ServeHTTP(w http.ResponseWriter, r *http.Request) { s.mux.ServeHTTP(w, r) }

// Stats returns a copy of the link, so callers cannot change the store behind its lock.
func (s *Store) Stats(code string) (Link, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	link, ok := s.links[code]
	if !ok {
		return Link{}, ErrNotFound
	}
	return *link, nil
}

func (s *Server) stats(w http.ResponseWriter, r *http.Request) {
	link, err := s.store.Stats(r.PathValue("code"))
	if err != nil {
		writeError(w, http.StatusNotFound, "not found")
		return
	}
	writeJSON(w, http.StatusOK, link)
}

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
Maps in Go are not safe for concurrent writes — the runtime even crashes on purpose when it detects them — and `Visits++` is a read-modify-write that loses updates. Holding one mutex for each operation makes them atomic. Returning a copy from `Stats` means nobody can read or change a `Link` without the lock.

## Hints
1. Add `mu sync.Mutex` to `Store`; start each method with `s.mu.Lock()` and `defer s.mu.Unlock()`.
2. `Stats` returns `*link` (a copy of the struct), not the pointer.
3. `"GET /stats/{code}"` doesn't clash with `"GET /{code}"`: patterns match whole path segments.

## Tests
```test name="Stats endpoint"
@@append
func main() {
	srv := NewServer(NewStore())
	request(srv, "POST", "/shorten", `{"url": "https://go.dev"}`)
	request(srv, "GET", "/g8", "")
	request(srv, "GET", "/g8", "")
	r := request(srv, "GET", "/stats/g8", "")
	fmt.Println(r.Code, strings.TrimSpace(r.Body.String()))
	fmt.Println(request(srv, "GET", "/stats/nope", "").Code)
}
@@expect
200 {"code":"g8","url":"https://go.dev","visits":2}
404
```
```test name="Safe under concurrency"
@@append
func main() {
	store := NewStore()
	code, _ := store.Shorten("https://go.dev")
	var wg sync.WaitGroup
	codes := make(chan string, 50)
	for i := 0; i < 50; i++ {
		wg.Add(2)
		go func() { defer wg.Done(); store.Resolve(code) }()
		go func(i int) {
			defer wg.Done()
			c, _ := store.Shorten(fmt.Sprintf("https://example.com/%d", i))
			codes <- c
		}(i)
	}
	wg.Wait()
	close(codes)
	unique := map[string]bool{}
	for c := range codes {
		unique[c] = true
	}
	link, _ := store.Stats(code)
	fmt.Println(link.Visits, len(unique))
}
@@expect
50 50
```
