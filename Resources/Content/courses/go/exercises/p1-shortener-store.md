---
id: go-proj-shortener-1
title: "URL shortener 1/3: the store"
kind: project
difficulty: intermediate
runtime: go
project: go-proj-shortener
skills: go-project, go-types, go-collections
---
## Description
Write the heart of the service, without any HTTP yet. The tests add their own `main`.

- `Encode(n int) string` writes `n` in base 62 with the given `alphabet`: `Encode(0)` is `"0"`, `Encode(62)` is `"10"`, `Encode(1000)` is `"g8"`.
- `Store` keeps the links by code and the code of each URL. Codes are `Encode(1000)`, `Encode(1001)`, … in creation order.
- `Shorten(url)` accepts only URLs that start with `http://` or `https://` **and** have something after it; otherwise it returns an error that wraps `ErrInvalidURL`. Shortening the same URL twice returns the same code.
- `Resolve(code)` returns the URL and counts a visit in the link's `Visits`; an unknown code returns `ErrNotFound`.

## Objective
Model the domain with structs, maps and sentinel errors.

## Starter
```go file=main.go
package main

import (
	"errors"
	"fmt"
)

var (
	ErrInvalidURL = errors.New("invalid URL")
	ErrNotFound   = errors.New("not found")
)

const alphabet = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"

// Encode writes n in base 62 using alphabet (0 → "0").
func Encode(n int) string {
	return ""
}

type Link struct {
	Code   string
	URL    string
	Visits int
}

type Store struct {
	// TODO: the links by code, the codes by URL, and the next number to encode
}

func NewStore() *Store {
	return &Store{}
}

// Shorten returns the code for url, creating one if needed.
func (s *Store) Shorten(url string) (string, error) {
	return "", fmt.Errorf("not implemented")
}

// Resolve returns the URL for code and counts a visit.
func (s *Store) Resolve(code string) (string, error) {
	return "", ErrNotFound
}
```

## Solution
```go file=main.go
package main

import (
	"errors"
	"fmt"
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
```

## Explanation
Two maps give O(1) lookups in both directions. `fmt.Errorf("%w: …", ErrInvalidURL, …)` adds detail while keeping the sentinel, so callers test it with `errors.Is` instead of comparing messages. Links are stored as pointers so `Resolve` can update `Visits` in place.

## Hints
1. Base 62: repeatedly take `n % 62` as the next digit (from the right) and divide by 62.
2. Store fields: `links map[string]*Link`, `byURL map[string]string`, `next int` (start at 1000) — maps must be created in `NewStore`.
3. `strings.HasPrefix(url, "https://") && len(url) > len("https://")`.

## Tests
```test name="Base 62"
@@append
func main() {
	fmt.Println(Encode(0), Encode(61), Encode(62), Encode(1000), Encode(238327))
}
@@expect
0 Z 10 g8 ZZZ
```
```test name="Shorten and resolve"
@@append
func main() {
	s := NewStore()
	a, _ := s.Shorten("https://go.dev")
	b, _ := s.Shorten("https://example.com/a?b=1")
	again, _ := s.Shorten("https://go.dev")
	url, err := s.Resolve(b)
	fmt.Println(a, b, again == a, url, err)
}
@@expect
g8 g9 true https://example.com/a?b=1 <nil>
```
```test name="Typed errors" hidden
@@append
func main() {
	s := NewStore()
	_, err1 := s.Shorten("ftp://example.com")
	_, err2 := s.Shorten("https://")
	_, err3 := s.Resolve("nope")
	fmt.Println(errors.Is(err1, ErrInvalidURL), errors.Is(err2, ErrInvalidURL), errors.Is(err3, ErrNotFound))
}
@@expect
true true true
```
