#lang racket

(require "../racket-localised.rkt"
         "../alias-registry.rkt")

;; Example: Struct Localization
;; This demonstrates defining structs in different locales

(printf "=== Struct Localization Examples ===\n\n")

;; 1. Setup aliases for a Person struct
(printf "1. Setting up aliases for Person struct:\n")
(register-struct-alias 'person 'he-IL 'אדם)
(register-field-alias 'person 'name 'he-IL 'שם)
(register-field-alias 'person 'age 'he-IL 'גיל)
(register-field-alias 'person 'city 'he-IL 'עיר)

(register-struct-alias 'person 'es-ES 'persona)
(register-field-alias 'person 'name 'es-ES 'nombre)
(register-field-alias 'person 'age 'es-ES 'edad)
(register-field-alias 'person 'city 'es-ES 'ciudad)

(printf "   Registered aliases for Hebrew and Spanish\n")

;; 2. Define struct in English
(printf "\n2. Defining struct in English:\n")
(define-struct-loc (person name age city) #:locale en-US)
(define alice (person "Alice" 30 "New York"))
(printf "   Created: ~a\n" alice)
(printf "   Name: ~a, Age: ~a, City: ~a\n" 
        (person-name alice) (person-age alice) (person-city alice))

;; 3. Define equivalent struct in Hebrew
(printf "\n3. Defining equivalent struct in Hebrew:\n")
(struct-loc (אדם שם גיל עיר) #:locale he-IL)  ; Using shorter alias
(define מרים (אדם "מרים" 25 "תל אביב"))
(printf "   Created: ~a\n" מרים)
(printf "   שם: ~a, גיל: ~a, עיר: ~a\n" 
        (אדם-שם מרים) (אדם-גיל מרים) (אדם-עיר מרים))

;; 4. Define equivalent struct in Spanish
(printf "\n4. Defining equivalent struct in Spanish:\n")
(define-struct-loc (persona nombre edad ciudad) #:locale es-ES)
(define carlos (persona "Carlos" 35 "Madrid"))
(printf "   Created: ~a\n" carlos)
(printf "   Nombre: ~a, Edad: ~a, Ciudad: ~a\n" 
        (persona-nombre carlos) (persona-edad carlos) (persona-ciudad carlos))

;; 5. Show alias registry information
(printf "\n5. Alias registry information:\n")
(printf "   Available locales for person: ~a\n" (locales-for-struct 'person))
(printf "   Hebrew name for person: ~a\n" (struct-name-for-locale 'person 'he-IL))
(printf "   Spanish name for 'name' field: ~a\n" (field-name-for-locale 'person 'name 'es-ES))

;; 6. Demonstrate struct compatibility within locale
(printf "\n6. Struct type checking:\n")
(printf "   Is alice a person? ~a\n" (person? alice))
(printf "   Is מרים an אדם? ~a\n" (אדם? מרים))
(printf "   Is carlos a persona? ~a\n" (persona? carlos))

(printf "\n=== Struct localization examples completed ===\n")
