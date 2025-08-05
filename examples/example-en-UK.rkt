#lang racket-en-UK

(define colour "Grey")
(define-values (a b) (values 3 4))
(define-struct point (x y))
(match colour
  ["Grey" #t]
  [_ #f])

(lambda (n) (* n n))
(module test-module racket
  (define y 20))

(error "Custom error")
