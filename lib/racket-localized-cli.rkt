#lang racket

(require racket/cmdline
         racket-localized-registry
         racket/local
         racket/file)

;; Command: register alias
(define (cmd-register-alias struct canonical-loc canonical-name locale local-name)
  (register-struct-alias (string->symbol struct) (string->symbol canonical-loc) (string->symbol canonical-name))
  (register-struct-alias (string->symbol struct) (string->symbol locale) (string->symbol local-name))
  (printf "Registered aliases for ~a: ~a (~a), ~a (~a)\n"
          struct canonical-name canonical-loc local-name locale))

;; Command: load aliases from JSON file
(define (cmd-load-aliases path)
  (load-aliases-from-json path)
  (printf "Loaded aliases from ~a\n" path))

;; Command line entrypoint
(define (main args)
  (command-line
    #:program "racket-localized"
    #:once-each
    [("-r" "--register-alias") struct canonical-loc canonical-name locale local-name
     (cmd-register-alias struct canonical-loc canonical-name locale local-name)]
    [("-l" "--load-aliases") path
     (cmd-load-aliases path)]
    [("-h" "--help") "Show this help message"
     (printf "Usage:\n")
     (printf "  racket-localized --register-alias STRUCT CANONICAL-LOCALE CANONICAL-NAME LOCALE LOCAL-NAME\n")
     (printf "  racket-localized --load-aliases FILE\n")
     (exit 0)]
    #:args rest
    (printf "Unknown args: ~a\n" rest)
    (exit 1)))

(provide main)
