#!/usr/bin/env racket
#lang racket

;; Coverage runner for racket-localised using the cover package

(require cover
         racket/file
         racket/path)

;; Source files to track coverage for
(define source-files
  '("racket-localised.rkt"
    "racket-localised-core.rkt"
    "racket-localised-struct.rkt"
    "racket-localised-match.rkt"
    "alias-registry.rkt"
    "locale-tools.rkt"))

;; Test files to run
(define test-files
  '("tests/test-alias-registry.rkt"
    "tests/test-locale-tools.rkt"
    "tests/test-comprehensive.rkt"
    "tests/test-cross-locale-composition.rkt"))

;; Example files to run
(define example-files
  '("examples/basic-syntax.rkt"
    "examples/struct-localization.rkt"
    "examples/cross-locale-composition.rkt"))

(define (run-with-coverage format-type)
  (printf "=== Running racket-localised with Coverage ===\n\n")
  
  ;; Ensure coverage directory exists
  (unless (directory-exists? "coverage")
    (make-directory "coverage"))
  
  ;; Run coverage
  (cover
    (λ ()
      (printf "Running tests...\n")
      (for ([test-file test-files])
        (printf "  Loading ~a\n" test-file)
        (with-handlers ([exn:fail? (λ (e) 
                                     (printf "  ❌ Test failed: ~a\n" (exn-message e)))])
          (dynamic-require (string->path test-file) #f)))
      
      (printf "\nRunning examples...\n")
      (for ([example-file example-files])
        (printf "  Loading ~a\n" example-file)
        (with-handlers ([exn:fail? (λ (e) 
                                     (printf "  ❌ Example failed: ~a\n" (exn-message e)))])
          (dynamic-require (string->path example-file) #f))))
    
    #:src source-files
    #:coverage-dir "coverage"
    #:format (list format-type)))

(define (generate-lcov)
  (printf "=== Generating LCOV Coverage Report ===\n\n")
  (run-with-coverage 'lcov)
  (printf "\n✅ LCOV coverage report generated in coverage/\n")
  (printf "View with: genhtml coverage/coverage.info -o coverage/html\n"))

(define (generate-html)
  (printf "=== Generating HTML Coverage Report ===\n\n")
  (run-with-coverage 'html)
  (printf "\n✅ HTML coverage report generated in coverage/\n")
  (printf "Open coverage/index.html in your browser\n"))

(define (generate-coveralls)
  (printf "=== Generating Coveralls Coverage Report ===\n\n")
  (run-with-coverage 'coveralls)
  (printf "\n✅ Coveralls coverage report generated in coverage/\n"))

(define (show-coverage-summary)
  (printf "=== Coverage Summary ===\n\n")
  (run-with-coverage 'text)
  (printf "\n✅ Coverage analysis completed\n"))

(define (main args)
  (match args
    [(list "lcov")
     (generate-lcov)]
    [(list "html")
     (generate-html)]
    [(list "coveralls")
     (generate-coveralls)]
    [(list "summary")
     (show-coverage-summary)]
    [(list "all")
     (show-coverage-summary)
     (printf "\n")
     (generate-html)
     (printf "\n")
     (generate-lcov)]
    [_
     (printf "racket-localised Coverage Runner\n\n")
     (printf "Usage:\n")
     (printf "  racket coverage.rkt lcov       # Generate LCOV format\n")
     (printf "  racket coverage.rkt html       # Generate HTML report\n")
     (printf "  racket coverage.rkt coveralls  # Generate Coveralls format\n")
     (printf "  racket coverage.rkt summary    # Show text summary\n")
     (printf "  racket coverage.rkt all        # Generate all formats\n")
     (printf "\nNote: Requires 'cover' package: raco pkg install cover\n")
     (printf "\nFor LCOV HTML generation, install lcov:\n")
     (printf "  Ubuntu/Debian: sudo apt install lcov\n")
     (printf "  macOS: brew install lcov\n")]))

;; Check if cover package is available
(with-handlers ([exn:fail? (λ (e) 
                             (printf "❌ Cover package not installed.\n")
                             (printf "Install with: raco pkg install cover\n")
                             (exit 1))])
  (dynamic-require 'cover #f))

;; Run the main function
(main (vector->list (current-command-line-arguments)))
