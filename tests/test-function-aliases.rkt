#lang racket

;; Test function alias registration and lookup

(require "../alias-registry.rkt"
         rackunit)

(printf "=== Testing Function Alias Registry ===\n")

;; Test function alias registration
(test-case "Function alias registration"
  (register-function-alias 'printf 'he-IL 'הדפס)
  (register-function-alias 'map 'he-IL 'מפה)
  (register-function-alias 'filter 'he-IL 'סנן)
  
  ;; Test lookup
  (check-equal? (function-name-for-locale 'printf 'he-IL) 'הדפס)
  (check-equal? (function-name-for-locale 'map 'he-IL) 'מפה)
  (check-equal? (function-name-for-locale 'filter 'he-IL) 'סנן)
  
  ;; Test fallback for non-existent locale
  (check-equal? (function-name-for-locale 'printf 'es-ES) 'printf)
  
  ;; Test fallback for non-existent function
  (check-equal? (function-name-for-locale 'nonexistent 'he-IL) 'nonexistent))

;; Test multiple locales for same function
(test-case "Multiple locales for same function"
  (register-function-alias 'length 'he-IL 'אורך)
  (register-function-alias 'length 'es-ES 'longitud)
  
  (check-equal? (function-name-for-locale 'length 'he-IL) 'אורך)
  (check-equal? (function-name-for-locale 'length 'es-ES) 'longitud)
  (check-equal? (function-name-for-locale 'length 'en-US) 'length))

;; Test overwriting aliases
(test-case "Overwriting function aliases"
  (register-function-alias 'test-func 'he-IL 'בדיקה1)
  (check-equal? (function-name-for-locale 'test-func 'he-IL) 'בדיקה1)
  
  ;; Overwrite with new alias
  (register-function-alias 'test-func 'he-IL 'בדיקה2)
  (check-equal? (function-name-for-locale 'test-func 'he-IL) 'בדיקה2))

(printf "All function alias tests passed!\n")
