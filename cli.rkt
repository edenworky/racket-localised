#!/usr/bin/env racket
#lang racket

(require "locale-tools.rkt"
         "alias-registry.rkt")

;; Simple CLI for racket-localised tools

(define (show-help)
  (displayln "racket-localised CLI Tools")
  (displayln "")
  (displayln "Usage:")
  (displayln "  racket cli.rkt create-locale <lang-tag> <define-name> <define-values-name>")
  (displayln "  racket cli.rkt export-aliases <output-file>")
  (displayln "  racket cli.rkt import-aliases <input-file>")
  (displayln "  racket cli.rkt register-struct <canonical> <locale> <localized>")
  (displayln "  racket cli.rkt register-field <struct> <field> <locale> <localized>")
  (displayln "  racket cli.rkt show-locales <struct-name>")
  (displayln "  racket cli.rkt generate-extension <original-package> <locale>")
  (displayln "")
  (displayln "Examples:")
  (displayln "  racket cli.rkt create-locale es-ES definir definir-valores")
  (displayln "  racket cli.rkt register-struct user he-IL משתמש")
  (displayln "  racket cli.rkt register-field user name he-IL שם")
  (displayln "  racket cli.rkt export-aliases aliases.json"))

(define (main args)
  (match args
    [(list "create-locale" lang-tag define-name define-values-name)
     (create-locale lang-tag (string->symbol define-name) (string->symbol define-values-name))]
    
    [(list "export-aliases" output-file)
     (export-aliases-to-json output-file)]
    
    [(list "import-aliases" input-file)
     (import-aliases-from-json input-file)]
    
    [(list "register-struct" canonical locale localized)
     (register-struct-alias (string->symbol canonical) 
                           (string->symbol locale) 
                           (string->symbol localized))
     (printf "Registered struct alias: ~a (~a) -> ~a\n" canonical locale localized)]
    
    [(list "register-field" struct field locale localized)
     (register-field-alias (string->symbol struct)
                          (string->symbol field)
                          (string->symbol locale)
                          (string->symbol localized))
     (printf "Registered field alias: ~a.~a (~a) -> ~a\n" struct field locale localized)]
    
    [(list "show-locales" struct-name)
     (define locales (locales-for-struct (string->symbol struct-name)))
     (printf "Available locales for ~a: ~a\n" struct-name locales)
     (for ([locale (in-list locales)])
       (printf "  ~a: ~a\n" locale (struct-name-for-locale (string->symbol struct-name) locale)))]
    
    [(list "generate-extension" original-package locale)
     (generate-extension-package original-package locale)]
    
    [(list "help")
     (show-help)]
    
    [_
     (displayln "Invalid command. Use 'help' for usage information.")
     (show-help)]))

;; Run the CLI
(main (vector->list (current-command-line-arguments)))
