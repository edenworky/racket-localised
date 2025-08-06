#lang racket

(require rackunit
         "../racket-localised.rkt"
         "../alias-registry.rkt"
         "../racket-localised-match.rkt")

(module+ test
  ;; Setup test structs for multiple locales
  (register-struct-with-fields 'calculator '(value operation) 'en-US)
  (register-struct-alias 'calculator 'he-IL 'מחשבון)
  (register-field-alias 'calculator 'value 'he-IL 'ערך)
  (register-field-alias 'calculator 'operation 'he-IL 'פעולה)
  (register-struct-alias 'calculator 'fr-FR 'calculatrice)
  (register-field-alias 'calculator 'value 'fr-FR 'valeur)
  (register-field-alias 'calculator 'operation 'fr-FR 'opération)

  (define-struct-loc (calculator value operation) #:locale en-US)
  (struct-loc (מחשבון ערך פעולה) #:locale he-IL)
  (define-struct-loc (calculatrice valeur opération) #:locale fr-FR)

  (test-case "Functions defined in different locales can be composed"
    ;; English function - adds 5
    (define-loc (english-add-five calc)
      (calculator (+ (calculator-value calc) 5) 
                  (string-append (calculator-operation calc) " +5")))
    
    ;; Hebrew function - multiplies by 2
    (define-loc (מכפיל-בשתיים מח)
      (מחשבון (* (מחשבון-ערך מח) 2)
               (string-append (מחשבון-פעולה מח) " ×2")))
    
    ;; French function - subtracts 3
    (define-loc (soustraire-trois calc)
      (calculatrice (- (calculatrice-valeur calc) 3)
                    (string-append (calculatrice-opération calc) " -3")))
    
    ;; Test individual functions
    (define start-calc (calculator 10 "start"))
    (define after-english (english-add-five start-calc))
    (check-equal? (calculator-value after-english) 15)
    
    ;; Convert and test Hebrew function
    (define hebrew-input (מחשבון (calculator-value after-english) 
                                (calculator-operation after-english)))
    (define after-hebrew (מכפיל-בשתיים hebrew-input))
    (check-equal? (מחשבון-ערך after-hebrew) 30)
    
    ;; Convert and test French function
    (define french-input (calculatrice (מחשבון-ערך after-hebrew)
                                       (מחשבון-פעולה after-hebrew)))
    (define final-result (soustraire-trois french-input))
    (check-equal? (calculatrice-valeur final-result) 27)
    (check-true (string-contains? (calculatrice-opération final-result) "+5"))
    (check-true (string-contains? (calculatrice-opération final-result) "×2"))
    (check-true (string-contains? (calculatrice-opération final-result) "-3")))

  (test-case "Higher-order functions work across locales"
    ;; Create a higher-order function that applies operations in sequence
    (define-loc (create-operation-chain . operations)
      (lambda-loc (initial-calc)
        (for/fold ([current initial-calc])
                  ([op operations])
          (op current))))
    
    ;; Define operations in different locales
    (define-loc (double-en calc)
      (calculator (* (calculator-value calc) 2) "doubled"))
    
    (define-loc (הוסף-עשר מח)
      (מחשבון (+ (מחשבון-ערך מח) 10) "added-10"))
    
    (define-loc (diviser-par-deux calc)
      (calculatrice (/ (calculatrice-valeur calc) 2) "divided-by-2"))
    
    ;; Create a chain that uses all three locales
    (define multilingual-chain
      (create-operation-chain
        double-en
        (lambda-loc (c) (הוסף-עשר (מחשבון (calculator-value c) (calculator-operation c))))
        (lambda-loc (c) (diviser-par-deux (calculatrice (מחשבון-ערך c) (מחשבון-פעולה c))))))
    
    ;; Test the chain: 5 → double(10) → add10(20) → divide2(10)
    (define result (multilingual-chain (calculator 5 "start")))
    (check-equal? (calculatrice-valeur result) 10))

  (test-case "Pattern matching works across locales in composition"
    ;; Function that processes different locale structs
    (define-loc (process-any-calculator input)
      (cond
        [(calculator? input)
         (match-loc input
           [(calculator value operation)
            (format "English: ~a (~a)" value operation)])]
        [(מחשבון? input)
         (localised-match 'he-IL input
           [(מחשבון ערך פעולה)
            (format "Hebrew: ~a (~a)" ערך פעולה)])]
        [(calculatrice? input)
         (localised-match 'fr-FR input
           [(calculatrice valeur opération)
            (format "French: ~a (~a)" valeur opération)])]
        [else "Unknown calculator type"]))
    
    ;; Test with different locale structs
    (check-equal? (process-any-calculator (calculator 42 "test"))
                  "English: 42 (test)")
    (check-equal? (process-any-calculator (מחשבון 24 "בדיקה"))
                  "Hebrew: 24 (בדיקה)")
    (check-equal? (process-any-calculator (calculatrice 84 "test"))
                  "French: 84 (test)"))

  (test-case "Error handling works across locales"
    ;; Functions that can fail in different locales
    (define-loc (safe-divide-en calc divisor)
      (if (= divisor 0)
          (error-loc "Cannot divide by zero (English)")
          (calculator (/ (calculator-value calc) divisor) "divided")))
    
    (define-loc (חלוקה-בטוחה מח מחלק)
      (if (= מחלק 0)
          (error-loc "לא ניתן לחלק באפס (Hebrew)")
          (מחשבון (/ (מחשבון-ערך מח) מחלק) "חולק")))
    
    ;; Test error propagation
    (check-exn exn:fail?
               (λ () (safe-divide-en (calculator 10 "test") 0)))
    (check-exn exn:fail?
               (λ () (חלוקה-בטוחה (מחשבון 10 "test") 0)))
    
    ;; Test successful operations
    (define result1 (safe-divide-en (calculator 20 "test") 4))
    (check-equal? (calculator-value result1) 5)
    
    (define result2 (חלוקה-בטוחה (מחשבון 15 "test") 3))
    (check-equal? (מחשבון-ערך result2) 5)))
