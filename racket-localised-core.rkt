#lang racket
(provide define-loc
         define-values-loc
         match-loc
         lambda-loc
         module-loc
         error-loc
         require-loc)

(require syntax/parse)

;; define-loc
(define-syntax (define-loc stx)
  (syntax-case stx ()
    [(_ name val)
     #'(define name val)]
    [(_ (name args ...) body ...)
     #'(define (name args ...) body ...)]
    [_
     (raise-syntax-error #f "שגיאה תחבירית בלהגדיר" stx)]))

;; define-values-loc
(define-syntax (define-values-loc stx)
  (syntax-case stx ()
    [(_ (vars ...) expr ...)
     #'(define-values (vars ...) expr ...)]
    [_
     (raise-syntax-error #f "שגיאה תחבירית בלהגדיר־ערכים" stx)]))


;; match-loc
(define-syntax (match-loc stx)
  (syntax-case stx ()
    [(_ expr clause ...)
     #'(match expr clause ...)]
    [_
     (raise-syntax-error #f "שגיאה תחבירית בהתאמה" stx)]))

;; lambda-loc
(define-syntax (lambda-loc stx)
  (syntax-case stx ()
    [(_ (args ...) body ...)
     #'(lambda (args ...) body ...)]
    [_
     (raise-syntax-error #f "שגיאה תחבירית בפונקציה" stx)]))

;; module-loc
(define-syntax (module-loc stx)
  (syntax-case stx ()
    [(_ name lang body ...)
     #'(module name lang body ...)]
    [_
     (raise-syntax-error #f "שגיאה תחבירית במודול" stx)]))

;; error-loc
(define-syntax (error-loc stx)
  (syntax-case stx ()
    [(_ msg ...)
     #'(error msg ...)]
    [_
     (raise-syntax-error #f "שגיאה: error מצפה לטקסט שגיאה" stx)]))

;; require-loc with module name translation support
(define-syntax (require-loc stx)
  (syntax-case stx ()
    [(_ spec ...)
     (with-syntax ([translated-specs (map translate-module-spec (syntax->list #'(spec ...)))])
       #'(require . translated-specs))]
    [_
     (raise-syntax-error #f "שגיאה תחבירית בדרישה" stx)]))

;; Helper function to translate module specifications
(define-for-syntax (translate-module-spec spec-stx)
  (define spec (syntax->datum spec-stx))
  (cond
    ;; Handle simple module names like 'רקטה/קובץ
    [(symbol? spec)
     (define spec-str (symbol->string spec))
     (cond
       ;; Check if it contains Hebrew characters and a slash (indicating module path)
       [(and (regexp-match #rx"/" spec-str)
             (regexp-match #rx"[\u0590-\u05FF]" spec-str)) ; Hebrew Unicode range
        ;; Try to translate Hebrew module name to English
        (define translated (translate-hebrew-module-name spec-str))
        (datum->syntax spec-stx (string->symbol translated))]
       [else spec-stx])]
    ;; Handle other require forms (for, only-in, etc.) - pass through for now
    [else spec-stx]))

;; Helper function to translate Hebrew module names
(define-for-syntax (translate-hebrew-module-name hebrew-name)
  (define translations
    (hash "רקטה/קובץ" "racket/file"
          "רקטה/נתיב" "racket/path"
          "רקטה/רשימה" "racket/list"
          "רקטה/מחרוזת" "racket/string"
          "רקטה/מתמטיקה" "racket/math"
          "רקטה/מערכת" "racket/system"
          "רקטה/תאריך" "racket/date"
          "רקטה/פורמט" "racket/format"))
  (hash-ref translations hebrew-name hebrew-name))
