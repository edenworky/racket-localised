#lang racket
(require racket-localized-struct
         racket-localized-registry
         racket-localized-match)

;; Register canonical aliases for the user struct
(register-canonical-aliases 'user '(name email) 'en-US)
(define-struct-loc (user name email) #:locale en-US)

;; Register locale-specific aliases for the user struct
(register-struct-alias 'user 'he-IL 'משתמש)
(register-field-alias 'user 'name 'he-IL 'שם)
(register-field-alias 'user 'email 'he-IL 'אימייל)
(define-struct-loc (משתמש שם אימייל) #:locale he-IL)

;; Test struct creation
(define u (user "Alice" "alice@example.com"))
(define מ (משתמש "אליס" "alice@example.com"))

;; Predicates and accessors interchangeable
(displayln (user? u))       ; #t
(displayln (משתמש? מ))     ; #t
(displayln (משתמש? u))     ; #t
(displayln (user? מ))       ; #t

(displayln (user-name u))   ; "Alice"
(displayln (משתמש-שם מ))   ; "אליס"

;; Localized match example
(localized-match he-IL u
  [(משתמש שם אימייל)
   (printf "Matched user in Hebrew: ~a ~a\n" שם אימייל)]
  [_ (printf "No match\n")])
