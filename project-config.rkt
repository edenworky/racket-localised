#lang racket

;; Project-level configuration for racket-localised
(provide get-project-locale
         set-project-locale
         load-project-config
         create-project-config
         with-project-locale)

(require racket/file
         racket/path
         json)

;; Default configuration
(define default-config
  (hash "default-locale" "en-US"
        "auto-require" #f
        "locales-path" "locales"
        "cli-path" "racket-localised"))

;; Current project configuration
(define current-config (make-parameter default-config))

;; Get project locale
(define (get-project-locale)
  (hash-ref (current-config) "default-locale" "en-US"))

;; Set project locale
(define (set-project-locale locale)
  (current-config 
   (hash-set (current-config) "default-locale" locale)))

;; Load project configuration from racket-localised.json
(define (load-project-config [config-path "racket-localised.json"])
  (if (file-exists? config-path)
      (let ([config (call-with-input-file config-path read-json)])
        (current-config (hash-union default-config config))
        (printf "Loaded project configuration from ~a\n" config-path)
        (printf "Default locale: ~a\n" (get-project-locale)))
      (current-config default-config)))

;; Create project configuration file
(define (create-project-config locale [config-path "racket-localised.json"])
  (define config
    (hash "default-locale" locale
          "auto-require" #t
          "locales-path" "locales"
          "cli-path" "racket-localised"
          "description" (format "racket-localised project configuration for ~a" locale)))
  
  (call-with-output-file config-path
    (λ (out) (write-json config out #:indent 2))
    #:exists 'replace)
  
  (printf "Created project configuration: ~a\n" config-path)
  (printf "Default locale set to: ~a\n" locale)
  (printf "\nTo use in your code:\n")
  (printf "#lang racket\n")
  (printf "(require racket-localised/project-config)\n")
  (printf "(load-project-config)\n")
  (printf ";; Now you can use the default locale automatically\n"))

;; Execute code with project locale
(define-syntax-rule (with-project-locale body ...)
  (begin
    (load-project-config)
    (let ([locale (get-project-locale)])
      (when (not (equal? locale "en-US"))
        (dynamic-require (format "racket-localised/locales/~a/core" locale) #f)))
    body ...))
