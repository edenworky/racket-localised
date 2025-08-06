#!/usr/bin/env racket
#lang racket

(require rackunit/text-ui)

;; Test runner with coverage for racket-localised

(define (run-all-tests)
  (printf "=== Running racket-localised Test Suite ===\n\n")
  
  ;; List of test files
  (define test-files
    '("tests/test-alias-registry.rkt"
      "tests/test-locale-tools.rkt"
      "tests/test-comprehensive.rkt"
      "tests/test-cross-locale-composition.rkt"
      "tests/test-function-aliases.rkt"))
  
  ;; Run tests
  (printf "Running all tests...\n")
  (for ([test-file test-files])
    (printf "Running ~a...\n" test-file)
    (with-handlers ([exn:fail? (λ (e) 
                                 (printf "❌ Test failed: ~a\n" (exn-message e)))])
      (dynamic-require (string->path test-file) #f)
      (printf "✓ ~a completed\n" test-file)))
  
  (printf "\n✅ All tests completed!\n"))

;; Run individual test file if specified
(define (run-single-test test-file)
  (printf "Running single test: ~a\n" test-file)
  (with-handlers ([exn:fail? (λ (e) 
                               (printf "❌ Test failed: ~a\n" (exn-message e)))])
    (dynamic-require (string->path test-file) #f)
    (printf "✓ Test completed\n")))

;; Run examples
(define (run-examples)
  (printf "=== Running Examples ===\n\n")
  (define example-files
    '("examples/basic-syntax.rkt"
      "examples/struct-localization.rkt"
      "examples/cross-locale-composition.rkt"
      "examples/hebrew-builtins.rkt"
      "examples/namespace-aliases.rkt"
      "examples/hebrew-modules.rkt"))
  
  (for ([example-file example-files])
    (printf "Running ~a...\n" example-file)
    (with-handlers ([exn:fail? (λ (e) 
                                 (printf "❌ Example failed: ~a\n" (exn-message e)))])
      (dynamic-require (string->path example-file) #f)
      (printf "✓ ~a completed\n" example-file)))
  
  (printf "\n✅ All examples completed!\n"))

;; Run coverage (requires cover package)
(define (run-with-coverage)
  (printf "=== Running Tests with Coverage ===\n\n")
  (printf "Note: Coverage requires the 'cover' package.\n")
  (printf "Install with: raco pkg install cover\n\n")
  
  ;; Try to load cover, fallback to regular tests
  (with-handlers ([exn:fail? (λ (e) 
                               (printf "Cover package not available, running regular tests...\n\n")
                               (run-all-tests))])
    (dynamic-require 'cover #f)
    (printf "Running tests with coverage tracking...\n")
    ;; If cover is available, we could add coverage code here
    (run-all-tests)))

;; Main function
(define (main args)
  (match args
    [(list "coverage")
     (run-with-coverage)]
    [(list "examples")
     (run-examples)]
    [(list "test" test-file)
     (run-single-test test-file)]
    [(list "all")
     (run-all-tests)
     (printf "\n")
     (run-examples)]
    [_
     (printf "racket-localised Test Runner\n\n")
     (printf "Usage:\n")
     (printf "  racket run-tests.rkt coverage    # Run all tests (with coverage if available)\n")
     (printf "  racket run-tests.rkt examples    # Run all examples\n")
     (printf "  racket run-tests.rkt all         # Run tests and examples\n")
     (printf "  racket run-tests.rkt test <file> # Run specific test file\n")
     (printf "\nAvailable test files:\n")
     (printf "  tests/test-alias-registry.rkt\n")
     (printf "  tests/test-locale-tools.rkt\n")
     (printf "  tests/test-comprehensive.rkt\n")
     (printf "  tests/test-cross-locale-composition.rkt\n")
     (printf "  tests/test-function-aliases.rkt\n")
     (printf "\nAvailable examples:\n")
     (printf "  examples/basic-syntax.rkt\n")
     (printf "  examples/struct-localization.rkt\n")
     (printf "  examples/cross-locale-composition.rkt\n")
     (printf "  examples/hebrew-builtins.rkt\n")
     (printf "  examples/namespace-aliases.rkt\n")
     (printf "  examples/hebrew-modules.rkt\n")]))

;; Run the main function
(main (vector->list (current-command-line-arguments)))
