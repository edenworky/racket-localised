#!/usr/bin/env racket
#lang racket

(require racket/cmdline)

(define (create-locale lang-tag define-name define-values-name)
  (define base-dir "locales")
  (define locale-dir (build-path base-dir lang-tag))
  (unless (directory-exists? locale-dir)
    (mkdir locale-dir))
  (define core-file (build-path locale-dir "core.rkt"))
  (unless (file-exists? core-file)
    (call-with-output-file core-file
      (lambda (out)
        (fprintf out "#lang racket\n(require \"../../lib/racket-localized.rkt\")\n\n")
        (fprintf out "(provide ~a ~a)\n\n" define-name define-values-name)
        (fprintf out "(define ~a define-loc)\n" define-name)
        (fprintf out "(define ~a define-values-loc)\n" define-values-name)))
    (printf "Created locale ~a with core.rkt\n" lang-tag))
  (void))

(command-line
 #:program "racket-localized-create-locale"
 #:args (lang-tag define-name define-values-name)
 #:help
 "Create a new locale directory with localized core aliases.

 Usage:
   racket-localized-create-locale <lang-tag> <define-name> <define-values-name>

Example:
   racket-localized-create-locale es-ES definir definir-valores
"
 (create-locale lang-tag define-name define-values-name))
