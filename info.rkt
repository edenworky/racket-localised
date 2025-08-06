#lang info

(define name "racket-localised")
(define collection "racket-localised")
(define version "1.0.0")
(define deps '("base" "racket" "rackunit-lib"))
(define build-deps '("scribble-lib" "racket-doc" "cover-lib"))
(define scribblings '(("scribblings/racket-localised.scrbl" ())))
(define pkg-desc "Localized Racket support with flexible struct and pattern aliases across locales")
(define pkg-authors '("edenworky"))
(define license '(Apache-2.0 OR MIT))
(define raco-commands '(("localised" (submod "raco-localised" main) "racket-localised CLI tools" #f)))
