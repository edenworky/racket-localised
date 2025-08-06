#lang racket

(require racket/hash
         json
         )

(provide register-struct-alias register-field-alias register-struct-with-fields register-canonical-aliases load-aliases-from-json
         register-function-alias function-name-for-locale
         register-module-alias module-name-for-locale
         struct-name-registry struct-field-registry function-alias-registry module-alias-registry
         locales-for-struct struct-name-for-locale field-name-for-locale)

;; === Struct name registry: canonical-name -> locale -> localised-name ===
(define struct-name-registry (make-hash))

;; === Struct field registry: canonical-name -> canonical-field -> locale -> localised-field ===
(define struct-field-registry (make-hash))

;; === Function alias registry: canonical-function -> locale -> localised-function ===
(define function-alias-registry (make-hash))

;; === Module alias registry: canonical-module -> locale -> localised-module ===
(define module-alias-registry (make-hash))

;; Register a struct with its fields for a specific locale
(define (register-struct-with-fields canonical-name fields locale)
  (register-struct-alias canonical-name locale canonical-name)
  (for ([field fields])
    (register-field-alias canonical-name field locale field))
  (void))

;; Alias for backward compatibility
(define register-canonical-aliases register-struct-with-fields)

;; Register struct alias manually
(define (register-struct-alias canonical-name locale local-name)
  (hash-update! struct-name-registry canonical-name
                (λ (old)
                  (hash-update old locale (λ (_) local-name) local-name))
                (hash locale local-name)))

;; Register field alias manually
(define (register-field-alias canonical-name canonical-field locale local-field)
  (hash-update! struct-field-registry canonical-name
                (λ (old)
                  (hash-update old canonical-field
                               (λ (field-map)
                                 (hash-update field-map locale (λ (_) local-field) local-field))
                               (hash locale local-field)))
                (hash canonical-field (hash locale local-field))))

;; Get locales registered for a canonical struct
(define (locales-for-struct canonical-name)
  (hash-keys (hash-ref struct-name-registry canonical-name #hash())))

;; Get localized struct name for locale, fallback canonical name
(define (struct-name-for-locale canonical-name locale)
  (hash-ref (hash-ref struct-name-registry canonical-name #hash()) locale canonical-name))

;; Get localized field name for locale, fallback canonical field name
(define (field-name-for-locale canonical-name canonical-field locale)
  (hash-ref (hash-ref (hash-ref struct-field-registry canonical-name #hash())
                      canonical-field
                      #hash())
            locale
            canonical-field))

;; Register function alias manually
(define (register-function-alias canonical-function locale local-function)
  (hash-update! function-alias-registry canonical-function
                (λ (old)
                  (hash-update old locale (λ (_) local-function) local-function))
                (hash locale local-function)))

;; Get localized function name for locale, fallback canonical function name
(define (function-name-for-locale canonical-function locale)
  (hash-ref (hash-ref function-alias-registry canonical-function #hash()) locale canonical-function))

;; Register module alias manually
(define (register-module-alias canonical-module locale local-module)
  (hash-update! module-alias-registry canonical-module
                (λ (old)
                  (hash-update old locale (λ (_) local-module) local-module))
                (hash locale local-module)))

;; Get localized module name for locale, fallback canonical module name
(define (module-name-for-locale canonical-module locale)
  (hash-ref (hash-ref module-alias-registry canonical-module #hash()) locale canonical-module))

;; Load aliases from JSON file
;; JSON format example:
;; {
;;   "structs": {
;;     "user": {
;;       "he-IL": "משתמש",
;;       "en-UK": "user"
;;     }
;;   },
;;   "fields": {
;;     "user": {
;;       "name": {
;;         "he-IL": "שם",
;;         "en-UK": "name"
;;       },
;;       "email": {
;;         "he-IL": "אימייל"
;;       }
;;     }
;;   }
;; }
(define (load-aliases-from-json path)
  (define aliases (file->string path))
  (define data (string->jsexpr aliases))
  (for ([canonical (hash-keys (hash-ref data "structs" #hash()))])
    (for ([locale (hash-keys (hash-ref (hash-ref data "structs") canonical))])
      (register-struct-alias (string->symbol canonical)
                            (string->symbol locale)
                            (string->symbol (hash-ref (hash-ref (hash-ref data "structs") canonical) locale)))))
  (for ([canonical (hash-keys (hash-ref data "fields" #hash()))])
    (for ([field (hash-keys (hash-ref (hash-ref data "fields") canonical))])
      (for ([locale (hash-keys (hash-ref (hash-ref (hash-ref data "fields") canonical) field))])
        (register-field-alias (string->symbol canonical)
                             (string->symbol field)
                             (string->symbol locale)
                             (string->symbol (hash-ref (hash-ref (hash-ref (hash-ref data "fields") canonical) field) locale)))))))
