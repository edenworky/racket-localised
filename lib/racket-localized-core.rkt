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
