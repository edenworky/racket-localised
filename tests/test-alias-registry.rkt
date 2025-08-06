#lang racket
(require rackunit
         "../alias-registry.rkt")

(test-case
 "Can register struct aliases"
 (begin
   (register-struct-alias 'user 'he-IL 'משתמש)
   (check-equal? (struct-name-for-locale 'user 'he-IL) 'משתמש)))

(test-case
 "Can register field aliases"
 (begin
   (register-field-alias 'user 'name 'he-IL 'שם)
   (check-equal? (field-name-for-locale 'user 'name 'he-IL) 'שם)))

(test-case
 "Can register canonical aliases"
 (begin
   (register-canonical-aliases 'person '(name age) 'en-US)
   (check-equal? (struct-name-for-locale 'person 'en-US) 'person)
   (check-equal? (field-name-for-locale 'person 'name 'en-US) 'name)))
