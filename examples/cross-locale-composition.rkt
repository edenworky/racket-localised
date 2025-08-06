#lang racket

(require "../racket-localised.rkt"
         "../alias-registry.rkt"
         "../racket-localised-match.rkt")

;; Example: Cross-Locale Function Composition
;; This demonstrates composing functions defined in different locales

(printf "=== Cross-Locale Function Composition Examples ===\n\n")

;; Setup some structs for our examples
(register-struct-with-fields 'number '(value) 'en-US)
(register-struct-alias 'number 'he-IL 'מספר)
(register-field-alias 'number 'value 'he-IL 'ערך)
(register-struct-alias 'number 'fr-FR 'nombre)
(register-field-alias 'number 'value 'fr-FR 'valeur)

(define-struct-loc (number value) #:locale en-US)
(struct-loc (מספר ערך) #:locale he-IL)
(define-struct-loc (nombre valeur) #:locale fr-FR)

;; 1. English function - doubles a number
(printf "1. English function (doubler):\n")
(define-loc (english-doubler n)
  (if (number? n)
      (number (* 2 (number-value n)))
      (error-loc "Expected a number struct")))

(define test-num (number 5))
(define doubled (english-doubler test-num))
(printf "   english-doubler(5) = ~a (value: ~a)\n" doubled (number-value doubled))

;; 2. Hebrew function - adds 10 to a number
(printf "\n2. Hebrew function (מוסיף עשר):\n")
(define-loc (מוסיף-עשר מ)
  (if (מספר? מ)
      (מספר (+ 10 (מספר-ערך מ)))
      (error-loc "צפוי מבנה מספר")))  ; "Expected number struct"

(define מספר-בדיקה (מספר 3))
(define עם-עשר (מוסיף-עשר מספר-בדיקה))
(printf "   מוסיף-עשר(3) = ~a (ערך: ~a)\n" עם-עשר (מספר-ערך עם-עשר))

;; 3. French function - squares a number
(printf "\n3. French function (carré):\n")
(define-loc (carré num)
  (if (nombre? num)
      (nombre (* (nombre-valeur num) (nombre-valeur num)))
      (error-loc "Attendu une structure nombre")))  ; "Expected number structure"

(define test-nombre (nombre 4))
(define carré-result (carré test-nombre))
(printf "   carré(4) = ~a (valeur: ~a)\n" carré-result (nombre-valeur carré-result))

;; 4. Multi-locale composition function (Spanish)
(printf "\n4. Spanish composition function:\n")
(define-loc (procesador-multilingüe entrada)
  ;; This function composes the three functions above
  ;; Note: In practice, cross-struct compatibility would need more work
  (define step1 (english-doubler entrada))           ; Double it (English)
  (define step2-input (מספר (number-value step1)))   ; Convert to Hebrew struct
  (define step2 (מוסיף-עשר step2-input))            ; Add 10 (Hebrew)  
  (define step3-input (nombre (מספר-ערך step2)))     ; Convert to French struct
  (define step3 (carré step3-input))                 ; Square it (French)
  (nombre-valeur step3))                             ; Return final value

(define resultado (procesador-multilingüe test-num))
(printf "   procesador-multilingüe(5) = ~a\n" resultado)
(printf "   Process: 5 → double(10) → add10(20) → square(400)\n")

;; 5. Pattern matching across locales
(printf "\n5. Pattern matching across locales:\n")
(define-loc (analyze-number n locale)
  (match-loc locale
    ['en-US 
     (match-loc n
       [(number value) (printf "   English: Number with value ~a\n" value)])]
    ['he-IL
     (localised-match 'he-IL n
       [(מספר ערך) (printf "   Hebrew: מספר עם ערך ~a\n" ערך)])]
    ['fr-FR
     (localised-match 'fr-FR n
       [(nombre valeur) (printf "   French: Nombre avec valeur ~a\n" valeur)])]
    [_ (printf "   Unknown locale: ~a\n" locale)]))

(analyze-number test-num 'en-US)
(analyze-number מספר-בדיקה 'he-IL)
(analyze-number test-nombre 'fr-FR)

;; 6. Higher-order function composition
(printf "\n6. Higher-order function composition:\n")
(define-loc (create-multilingual-processor)
  (lambda-loc (input)
    ;; Create a pipeline of operations from different locales
    (define pipeline
      (list english-doubler
            (lambda-loc (x) (מוסיף-עשר (מספר (number-value x))))
            (lambda-loc (x) (carré (nombre (מספר-ערך x))))))
    
    ;; Apply the pipeline
    (define result
      (for/fold ([current input])
                ([func pipeline])
        (func current)))
    
    (if (nombre? result)
        (nombre-valeur result)
        result)))

(define multilingual-processor (create-multilingual-processor))
(define final-result (multilingual-processor (number 2)))
(printf "   Multilingual pipeline(2) = ~a\n" final-result)
(printf "   Process: 2 → double(4) → add10(14) → square(196)\n")

(printf "\n=== Cross-locale composition examples completed ===\n")
