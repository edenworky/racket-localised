#!/bin/bash
set -e

mkdir -p racket-localized/locales/{he-IL,en-UK,en-US}
mkdir -p racket-localized/lib
mkdir -p racket-localized/examples

# racket-localized-core.rkt (core macros)
cat > racket-localized/lib/racket-localized-core.rkt << 'EOF'
#lang racket
(provide define-loc
         define-values-loc
         define-struct-loc
         match-loc
         lambda-loc
         module-loc
         error-loc)

(require racket/syntax/parse
         racket/raise)

;; define-loc
(define-syntax (define-loc stx)
  (syntax-parse stx
    [(_ name:id val:expr)
     #'(define name val)]
    [(_ (name:id args:id ...) body ...)
     #'(define (name args ...) body ...)]
    [(_ . _)
     (raise-syntax-error #f "שגיאה תחבירית בלהגדיר" stx)]))

;; define-values-loc
(define-syntax (define-values-loc stx)
  (syntax-parse stx
    [(_ (vars:id ...) expr ...)
     (with-handlers ([exn:fail:syntax? (λ (e) (raise-syntax-error #f "שגיאה: שימוש לא תקין ב'להגדיר־ערכים'. צפה ל-(להגדיר־ערכים (x y ...) val1 val2 ...) " stx))])
       #'(define-values (vars ...) expr ...))]
    [(_ . _)
     (raise-syntax-error #f "שגיאה תחבירית בלהגדיר־ערכים" stx)]))

;; define-struct-loc
(define-syntax (define-struct-loc stx)
  (syntax-parse stx
    [(_ name:id fields:id ...)
     (with-handlers ([exn:fail:syntax? (λ (e) (raise-syntax-error #f "שגיאה בלהגדיר־מבנה" stx))])
       #'(define-struct name (fields ...)))]
    [(_ . _)
     (raise-syntax-error #f "שגיאה תחבירית בלהגדיר־מבנה" stx)]))

;; match-loc
(define-syntax (match-loc stx)
  (syntax-parse stx
    [(_ expr clause:clause ...)
     #'(match expr clause ...)]
    [(_ . _)
     (raise-syntax-error #f "שגיאה תחבירית בהתאמה" stx)]))

;; lambda-loc
(define-syntax (lambda-loc stx)
  (syntax-parse stx
    [(_ args:id ... body ...)
     #'(lambda (args ...) body ...)]
    [(_ . _)
     (raise-syntax-error #f "שגיאה תחבירית בפונקציה" stx)]))

;; module-loc
(define-syntax (module-loc stx)
  (syntax-parse stx
    [(_ name:id lang:id body ...)
     #'(module name lang body ...)]
    [(_ . _)
     (raise-syntax-error #f "שגיאה תחבירית במודול" stx)]))

;; error-loc
(define-syntax (error-loc stx)
  (syntax-parse stx
    [(_ msg:expr ...)
     #'(error msg ...)]
    [(_)
     (raise-syntax-error #f "שגיאה: error מצפה לטקסט שגיאה" stx)]))
EOF

# racket-localized.rkt (require core macros)
cat > racket-localized/lib/racket-localized.rkt << 'EOF'
#lang racket

(require "racket-localized-core.rkt")

(provide define-loc
         define-values-loc
         define-struct-loc
         match-loc
         lambda-loc
         module-loc
         error-loc)
EOF

# Hebrew locale core aliases
cat > racket-localized/locales/he-IL/core.rkt << 'EOF'
#lang racket
(require "../../lib/racket-localized.rkt")

(provide להגדיר
         להגדיר־ערכים
         להגדיר־מבנה
         התאמה
         פונקציה
         צור־יחידה
         שגיאה)

(define להגדיר define-loc)
(define להגדיר־ערכים define-values-loc)
(define להגדיר־מבנה define-struct-loc)
(define התאמה match-loc)
(define פונקציה lambda-loc)
(define צור־יחידה module-loc)
(define שגיאה error-loc)
EOF

# UK English locale core aliases (only overrides)
cat > racket-localized/locales/en-UK/core.rkt << 'EOF'
#lang racket
(require "../../lib/racket-localized.rkt")

(provide definir
         define-values
         define-struct
         match
         lambda
         module
         error)

(define definir define-loc)
(define define-values define-values-loc)
(define define-struct define-struct-loc)
(define match match-loc)
(define lambda lambda-loc)
(define module module-loc)
(define error error-loc)
EOF

# US English locale core aliases (no overrides, direct aliases)
cat > racket-localized/locales/en-US/core.rkt << 'EOF'
#lang racket
(require "../../lib/racket-localized.rkt")

(provide define
         define-values
         define-struct
         match
         lambda
         module
         error)

(define define define-loc)
(define define-values define-values-loc)
(define define-struct define-struct-loc)
(define match match-loc)
(define lambda lambda-loc)
(define module module-loc)
(define error error-loc)
EOF

# Example: Hebrew example file
cat > racket-localized/examples/example-he.rkt << 'EOF'
#lang racket-he-IL

(להגדיר x 10)
(להגדיר־ערכים (a b) (values 1 2))
(להגדיר־מבנה נקודה x y)
(התאמה x
  [(? number? n) (פונקציה (z) (+ n z))])

(פונקציה (n) (* n n))
(צור־יחידה test-module racket
  (להגדיר y 20))

(שגיאה "זו שגיאה מותאמת אישית")
EOF

# Example: UK English example file
cat > racket-localized/examples/example-en-UK.rkt << 'EOF'
#lang racket-en-UK

(definir colour "Grey")
(define-values (a b) (values 3 4))
(define-struct point (x y))
(match colour
  ["Grey" #t]
  [_ #f])

(lambda (n) (* n n))
(module test-module racket
  (define y 20))

(error "Custom error")
EOF

# CLI tool to scaffold new locale
cat > racket-localized/cli-create-locale.rkt << 'EOF'
#!/usr/bin/env racket
#lang racket

(require racket/cmdline)

(define (create-locale lang-tag define-name define-values-name)
  (define base-dir "locales")
  (define locale-dir (build-path base-dir lang-tag))
  (unless (directory-exists? locale-dir)
    (mkdir locale-dir))
  (define core-file (build-path locale-dir "core.rkt"))
  (unless (file-exists? core-file)
    (call-with-output-file core-file
      (lambda (out)
        (fprintf out "#lang racket\n(require \"../../lib/racket-localized.rkt\")\n\n")
        (fprintf out "(provide ~a ~a)\n\n" define-name define-values-name)
        (fprintf out "(define ~a define-loc)\n" define-name)
        (fprintf out "(define ~a define-values-loc)\n" define-values-name)))
    (printf "Created locale ~a with core.rkt\n" lang-tag))
  (void))

(command-line
 #:program "racket-localized-create-locale"
 #:args (lang-tag define-name define-values-name)
 #:help
 "Create a new locale directory with localized core aliases.

 Usage:
   racket-localized-create-locale <lang-tag> <define-name> <define-values-name>

Example:
   racket-localized-create-locale es-ES definir definir-valores
"
 (create-locale lang-tag define-name define-values-name))
EOF

chmod +x racket-localized/cli-create-locale.rkt

echo "Setup complete! Your racket-localized project with core macros, locales, examples, and CLI tool is ready."
echo "Run 'raco pkg install ./racket-localized' to install locally."
echo "Try examples in ./racket-localized/examples/"
echo "Use the CLI tool to scaffold locales: ./racket-localized/cli-create-locale.rkt"
