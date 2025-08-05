# racket-localised

Localized Racket support with flexible struct and pattern aliases across locales.

## Features

- Define structs with canonical and localized names/fields
- Automatic aliasing of predicates/accessors between locales
- Register manual aliases and load from JSON config files
- Localized pattern matching (`localized-match`)
- CLI tool for alias management and loading

## Usage

See `examples/usage.rkt` for a complete example of defining and using localized structs in English and Hebrew.

```racket
(require racket-localized-struct
         racket-localized-registry
         racket-localized-match)

;; Register aliases
(register-canonical-aliases 'user '(name email) 'en-US)

(register-struct-alias 'user 'he-IL 'משתמש)
(register-field-alias 'user 'name 'he-IL 'שם)
(register-field-alias 'user 'email 'he-IL 'אימייל)

;; Define structs
(define-struct-loc (user name email) #:locale en-US)
(define-struct-loc (משתמש שם אימייל) #:locale he-IL)

;; Use them:
(define u (user "Alice" "alice@example.com"))
(define מ (משתמש "אליס" "alice@example.com"))

(displayln (user? u))       ; #t
(displayln (משתמש? מ))     ; #t
(displayln (משתמש? u))     ; #t
(displayln (user? מ))       ; #t

(localized-match he-IL u
  [(משתמש שם אימייל)
   (printf "Matched user in Hebrew: ~a ~a\n" שם אימייל)])
```

## CLI

```bash
racket-localized --register-alias user en-US user he-IL משתמש
racket-localized --load-aliases aliases.json
```

## Installation

Install as a raco package or manually copy the files.

---

### How to proceed:

- Copy the files above into your repo
- Commit & push
- Run tests/examples with `racket examples/usage.rkt`
- Use `raco pkg install` to package or test CLI
