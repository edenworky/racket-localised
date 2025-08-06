#lang scribble/manual

@require[@for-label[racket/base
                    racket-localised
                    racket-localised/alias-registry
                    racket-localised/racket-localised-match]]

@title{racket-localised: Localized Programming Constructs for Racket}

@author{edenworky}

@defmodule[racket-localised]

The @racketmodname[racket-localised] library provides localized programming constructs, 
allowing developers to write Racket code using keywords and identifiers in their native 
language while maintaining full compatibility with standard Racket.

@section{Introduction}

@racketmodname[racket-localised] enables developers to write Racket programs using 
localized syntax and identifiers. The library supports multiple locales and provides 
tools for managing translations between canonical and localized names.

Key features include:
@itemlist[@item{Localized syntax macros with native error messages}
          @item{Struct localization across multiple languages}
          @item{Pattern matching with localized identifiers}
          @item{Alias registry for managing name mappings}
          @item{JSON import/export of configurations}]

@section{Quick Start}

@codeblock{
#lang racket

(require racket-localised
         racket-localised/alias-registry)

;; Register Hebrew aliases
(register-struct-alias 'user 'he-IL 'משתמש)
(register-field-alias 'user 'name 'he-IL 'שם)

;; Define struct in English
(define-struct-loc (user name age) #:locale en-US)
(define alice (user "Alice" 30))

;; Define equivalent struct in Hebrew
(struct-loc (משתמש שם גיל) #:locale he-IL)
(define מרים (משתמש "מרים" 25))
}

@section{Core Syntax}

@defform[(define-loc id expr)]{
Localized version of @racket[define]. Provides Hebrew error messages for syntax errors.

@racketblock[
(define-loc greeting "שלום עולם")
(define-loc (square x) (* x x))
]}

@defform[(define-values-loc (id ...) expr ...)]{
Localized version of @racket[define-values].

@racketblock[
(define-values-loc (x y) (values 1 2))
]}

@defform[(define-struct-loc (struct-name field ...) #:locale locale)]{
Defines a struct and registers it in the alias registry for the specified locale.

@racketblock[
(define-struct-loc (person name age) #:locale en-US)
(define-struct-loc (אדם שם גיל) #:locale he-IL)
]}

@defform[(struct-loc (struct-name field ...) #:locale locale)]{
Shorter alias for @racket[define-struct-loc].
}

@defform[(match-loc expr clause ...)]{
Localized version of @racket[match] with Hebrew error messages.
}

@defform[(lambda-loc (arg ...) body ...)]{
Localized version of @racket[lambda].
}

@defform[(error-loc msg ...)]{
Localized version of @racket[error].
}

@section{Alias Registry}

@defmodule[racket-localised/alias-registry]

The alias registry manages mappings between canonical and localized identifiers.

@defproc[(register-struct-alias [canonical-name symbol?] 
                                [locale symbol?] 
                                [local-name symbol?]) void?]{
Registers a localized name for a struct in a specific locale.

@racketblock[
(register-struct-alias 'user 'he-IL 'משתמש)
]}

@defproc[(register-field-alias [canonical-name symbol?] 
                               [canonical-field symbol?] 
                               [locale symbol?] 
                               [local-field symbol?]) void?]{
Registers a localized field name for a struct field in a specific locale.

@racketblock[
(register-field-alias 'user 'name 'he-IL 'שם)
]}

@defproc[(register-struct-with-fields [canonical-name symbol?] 
                                      [fields (listof symbol?)] 
                                      [locale symbol?]) void?]{
Registers a struct with all its fields for a specific locale. This is equivalent to 
calling @racket[register-struct-alias] and @racket[register-field-alias] for each field.

@racketblock[
(register-struct-with-fields 'person '(name age) 'en-US)
]}

@defproc[(struct-name-for-locale [canonical-name symbol?] 
                                 [locale symbol?]) symbol?]{
Returns the localized struct name for the given locale, or the canonical name if 
no localization exists.
}

@defproc[(field-name-for-locale [canonical-name symbol?] 
                                [canonical-field symbol?] 
                                [locale symbol?]) symbol?]{
Returns the localized field name for the given locale, or the canonical field name 
if no localization exists.
}

@defproc[(locales-for-struct [canonical-name symbol?]) (listof symbol?)]{
Returns a list of all locales that have been registered for the given struct.
}

@defproc[(load-aliases-from-json [path string?]) void?]{
Loads alias definitions from a JSON file. The JSON format should contain 
@racket["structs"] and @racket["fields"] objects with locale mappings.
}

@section{Localized Pattern Matching}

@defmodule[racket-localised/racket-localised-match]

@defform[(localised-match locale expr [pattern body] ...)]{
Pattern matching that supports localized struct and field names. The @racket[locale] 
parameter specifies which locale's names to use in the patterns.

@racketblock[
(localised-match 'he-IL person-instance
  [(אדם שם גיל)
   (printf "Name: ~a, Age: ~a\n" שם גיל)])
]}

@section{Locale Tools}

@defmodule[racket-localised/locale-tools]

Utilities for creating and managing locale configurations.

@defproc[(create-locale [lang-tag string?] 
                        [define-name symbol?] 
                        [define-values-name symbol?]) void?]{
Creates a new locale directory structure with a core.rkt file containing 
localized definitions.
}

@defproc[(export-aliases-to-json [output-path string?]) void?]{
Exports the current alias registry to a JSON file.
}

@defproc[(import-aliases-from-json [input-path string?]) void?]{
Imports alias definitions from a JSON file.
}

@section{Built-in Locales}

The library includes built-in support for:

@itemlist[@item{@bold{English (en-US, en-UK)}: Standard Racket syntax}
          @item{@bold{Hebrew (he-IL)}: Hebrew keywords with Hebrew error messages}]

Locale files are located in the @filepath{locales/} directory and provide 
localized versions of core constructs.

@section{Examples}

The library includes comprehensive examples:

@itemlist[@item{@filepath{examples/basic-syntax.rkt} - Core localized syntax}
          @item{@filepath{examples/struct-localization.rkt} - Multi-locale structs}
          @item{@filepath{examples/cross-locale-composition.rkt} - Cross-locale functions}]

@section{JSON Configuration Format}

Alias configurations can be exported and imported using JSON:

@verbatim{
{
  "structs": {
    "user": {
      "he-IL": "משתמש",
      "en-US": "user"
    }
  },
  "fields": {
    "user": {
      "name": {
        "he-IL": "שם",
        "en-US": "name"
      }
    }
  }
}}

@section{CLI Tools}

The library provides command-line tools for alias management:

@verbatim{
racket cli.rkt register-struct user he-IL משתמש
racket cli.rkt create-locale es-ES definir definir-valores
racket cli.rkt export-aliases aliases.json
}

@section{Testing}

Run the comprehensive test suite:

@verbatim{
racket run-tests.rkt all          # Run all tests and examples
racket run-tests.rkt coverage     # Run tests with coverage
racket run-tests.rkt examples     # Run examples only
}
