#lang racket
(require "../../racket-localised-core.rkt"
         "../../racket-localised-struct.rkt")

(provide תגדיר
         תגדיר־ערכים
         תגדיר־מבנה
         לפי
         פונקציה
         צור־מודולה
         שגיאה
         ;; Built-in function aliases
         הדפס
         מפה
         סנן
         קפל-שמאל
         קפל-ימין
         מילון
         וקטור
         רשימה
         עם-מטפלים
         חריגה:כשל?
         הודעת-חריגה
         אם
         דרוש
         ;; Additional useful functions
         אורך
         אחד
         שתיים
         שלוש
         זנב
         חבר
         הפוך
         מיין
         חלק
         שאר
         זוגי?
         אי-זוגי?
         חיובי?
         שלילי?
         אפס?
         מקסימום
         מינימום
         סכום
         מכפלה)

;; Core localized macros
(define-syntax-rule (תגדיר . args) (define-loc . args))
(define-syntax-rule (תגדיר־ערכים . args) (define-values-loc . args))
(define-syntax-rule (תגדיר־מבנה . args) (define-struct-loc . args))
(define-syntax-rule (לפי . args) (match-loc . args))
(define-syntax-rule (פונקציה . args) (lambda-loc . args))
(define-syntax-rule (צור־מודולה . args) (module-loc . args))
(define-syntax-rule (שגיאה . args) (error-loc . args))
(define-syntax-rule (דרוש . args) (require-loc . args))

;; Built-in function aliases
(define הדפס printf)
(define מפה map)
(define סנן filter)
(define קפל-שמאל foldl)
(define קפל-ימין foldr)
(define מילון hash)
(define וקטור vector)
(define רשימה list)
(define-syntax-rule (עם-מטפלים . args) (with-handlers . args))
(define חריגה:כשל? exn:fail?)
(define הודעת-חריגה exn-message)
(define-syntax-rule (אם . args) (if . args))

;; Additional useful functions
(define אורך length)
(define אחד first)
(define שתיים second)
(define שלוש third)
(define זנב rest)
(define חבר append)
(define הפוך reverse)
(define מיין sort)
(define חלק quotient)
(define שאר remainder)
(define זוגי? even?)
(define אי-זוגי? odd?)
(define חיובי? positive?)
(define שלילי? negative?)
(define אפס? zero?)
(define מקסימום max)
(define מינימום min)
(define סכום (lambda lst (apply + lst)))
(define מכפלה (lambda lst (apply * lst)))
