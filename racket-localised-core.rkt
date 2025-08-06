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

;; require-loc
(define-syntax (require-loc stx)
  (syntax-case stx ()
    [(_ spec ...)
     #'(require spec ...)]
    [_
     (raise-syntax-error #f "שגיאה תחבירית בדרישה" stx)]))
