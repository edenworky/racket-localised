#lang racket
(require "../../lib/racket-localized.rkt")

(provide תגדיר
         תגדיר־ערכים
         תגדיר־מבנה
         לפי
         פונקציה
         צור־מודולה
         שגיאה)

(define תגדיר define-loc)
(define תגדיר־ערכים define-values-loc)
(define תגדיר־מבנה define-struct-loc)
(define לפי match-loc)
(define פונקציה lambda-loc)
(define צור-מודולה module-loc)
(define שגיאה error-loc)
