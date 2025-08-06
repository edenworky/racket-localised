#lang racket

(require "../racket-localised.rkt"
         "../alias-registry.rkt"
         "../racket-localised-match.rkt")

;; Example showing the intended functionality with a working approach

(printf "=== Setting up aliases ===\n")

;; First, register aliases for Hebrew before defining structs
(register-struct-alias 'user 'he-IL 'משתמש)
(register-field-alias 'user 'name 'he-IL 'שם)
(register-field-alias 'user 'email 'he-IL 'אימייל)

;; Also register canonical English aliases
(register-canonical-aliases 'user '(name email) 'en-US)

(printf "Registered aliases for user struct\n")

;; Now define the struct in English
(printf "\n=== Defining struct in English ===\n")
(define-struct-loc (user name email) #:locale en-US)

;; Create instances using English constructor
(define alice (user "Alice" "alice@example.com"))
(printf "Created user: ~a\n" alice)
(printf "Alice's name: ~a\n" (user-name alice))
(printf "Alice's email: ~a\n" (user-email alice))
(printf "Is alice a user? ~a\n" (user? alice))

;; Show that the alias registry is working
(printf "\n=== Testing alias registry ===\n")
(printf "Available locales for user: ~a\n" (locales-for-struct 'user))
(printf "Hebrew name for user: ~a\n" (struct-name-for-locale 'user 'he-IL))
(printf "Hebrew name for 'name' field: ~a\n" (field-name-for-locale 'user 'name 'he-IL))

;; Now define the same struct in Hebrew - this demonstrates the concept
(printf "\n=== Defining equivalent struct in Hebrew ===\n")
(define-struct-loc (משתמש שם אימייל) #:locale he-IL)

;; Create Hebrew instance
(define מרים (משתמש "מרים" "miriam@example.com"))
(printf "Created Hebrew user: ~a\n" מרים)
(printf "מרים's שם: ~a\n" (משתמש-שם מרים))
(printf "מרים's אימייל: ~a\n" (משתמש-אימייל מרים))
(printf "Is מרים a משתמש? ~a\n" (משתמש? מרים))

;; Test basic localized syntax
(printf "\n=== Testing localized syntax ===\n")
(define-loc greeting "Hello World")
(printf "Greeting: ~a\n" greeting)

(define-values-loc (x y) (values 42 24))
(printf "Values: x=~a, y=~a\n" x y)

;; Test pattern matching
(printf "\n=== Testing pattern matching ===\n")
(match-loc alice
  [(user name email)
   (printf "Matched English user: name=~a, email=~a\n" name email)])

(match-loc מרים
  [(משתמש שם אימייל)
   (printf "Matched Hebrew user: שם=~a, אימייל=~a\n" שם אימייל)])

;; Test localized match
(printf "\n=== Testing localized pattern matching ===\n")
(localised-match 'en-US alice
  [(user name email)
   (printf "Localized match (English): name=~a, email=~a\n" name email)])

(localised-match 'he-IL מרים
  [(משתמש שם אימייל)
   (printf "Localized match (Hebrew): שם=~a, אימייל=~a\n" שם אימייל)])

(printf "\n=== Example completed ===\n")
(printf "Note: This demonstrates the core functionality.\n")
(printf "Cross-locale aliasing (using Hebrew names with English structs) would require\n")
(printf "more sophisticated macro techniques or a different approach.\n")
