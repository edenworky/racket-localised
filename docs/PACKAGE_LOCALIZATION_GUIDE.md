# Package Localization Guide

This guide explains how package authors can localize their Racket packages using the racket-localised framework.

## Overview

The racket-localised framework provides tools and patterns for making your Racket package accessible in multiple languages. This guide covers both localizing new packages from scratch and adding localization to existing packages.

## Quick Start

### For New Packages

1. **Add racket-localised as a dependency** in your `info.rkt`:
```racket
(define deps '("base" "racket-localised"))
```

2. **Use localized constructs** in your package:
```racket
#lang racket
(require racket-localised
         racket-localised/locales/he-IL/core)  ; or your target locale

(תגדיר (my-function x) (* x 2))  ; Hebrew define
```

3. **Provide localization support** for your package's functions.

### For Existing Packages

1. **Add racket-localised dependency**
2. **Create localization modules** alongside your existing code
3. **Provide localized aliases** for your package's public API
4. **Update documentation** with localized examples

## Detailed Implementation

### 1. Package Structure

Organize your localized package like this:

```
my-package/
├── info.rkt                    # Package info with racket-localised dependency
├── main.rkt                    # Main package module
├── core.rkt                    # Core functionality
├── locales/
│   ├── en-US/
│   │   ├── main.rkt           # English aliases (optional)
│   │   └── core.rkt           # English function aliases
│   ├── he-IL/
│   │   ├── main.rkt           # Hebrew aliases
│   │   └── core.rkt           # Hebrew function aliases
│   └── es-ES/
│       ├── main.rkt           # Spanish aliases
│       └── core.rkt           # Spanish function aliases
├── examples/
│   ├── basic-usage.rkt        # Multi-language examples
│   ├── hebrew-example.rkt     # Hebrew-specific example
│   └── spanish-example.rkt    # Spanish-specific example
└── docs/
    └── localization.md        # Localization documentation
```

### 2. Creating Localized Aliases

#### Method 1: Direct Aliases (Simple)

Create `locales/he-IL/main.rkt`:

```racket
#lang racket
(require racket-localised/locales/he-IL/core  ; Hebrew core
         "../../main.rkt")                    ; Your main module

(provide ;; Re-export original functions with Hebrew names
         (rename-out [my-function הפונקציה-שלי]
                     [another-function פונקציה-אחרת]
                     [data-structure מבנה-נתונים]))

;; Additional Hebrew-specific functionality
(תגדיר (עזר-עברי x)
  (הפונקציה-שלי (* x 2)))
```

#### Method 2: Using Alias Registry (Advanced)

Create `locales/he-IL/core.rkt`:

```racket
#lang racket
(require racket-localised/alias-registry
         racket-localised/locales/he-IL/core
         "../../core.rkt")

;; Register function aliases
(register-function-alias 'my-function 'he-IL 'הפונקציה-שלי)
(register-function-alias 'another-function 'he-IL 'פונקציה-אחרת)
(register-function-alias 'data-structure 'he-IL 'מבנה-נתונים)

;; Provide Hebrew aliases
(provide הפונקציה-שלי
         פונקציה-אחרת
         מבנה-נתונים)

;; Define the actual aliases
(תגדיר הפונקציה-שלי my-function)
(תגדיר פונקציה-אחרת another-function)
(תגדיר מבנה-נתונים data-structure)
```

### 3. Localizing Structs

If your package defines structs, localize them too:

```racket
;; In your main package
(struct person (name age city) #:transparent)

;; In locales/he-IL/core.rkt
(require racket-localised/alias-registry)

;; Register struct and field aliases
(register-struct-alias 'person 'he-IL 'אדם)
(register-field-alias 'person 'name 'he-IL 'שם)
(register-field-alias 'person 'age 'he-IL 'גיל)
(register-field-alias 'person 'city 'he-IL 'עיר)

;; Provide localized struct
(provide אדם אדם-שם אדם-גיל אדם-עיר)

;; Create Hebrew struct alias
(תגדיר־מבנה (אדם שם גיל עיר) #:locale he-IL)
```

### 4. Module-Level Localization

Create a localized entry point for your package:

```racket
;; locales/he-IL/main.rkt
#lang racket
(require racket-localised/locales/he-IL/core)

;; Import your package with Hebrew names
(דרוש "../../main.rkt")  ; Your main package
(דרוש "./core.rkt")      ; Hebrew aliases

(provide (all-from-out "./core.rkt"))

;; Hebrew-specific documentation or examples
(הדפס "ברוכים הבאים לחבילה המקומית!\n")
```

### 5. Error Messages

Localize error messages for better user experience:

```racket
;; In your core module
(define (my-function x)
  (unless (number? x)
    (error-loc "Expected number, got ~a" x))  ; Uses localized error
  (* x 2))

;; In Hebrew locale
(define (הפונקציה-שלי x)
  (unless (number? x)
    (שגיאה "צפוי מספר, התקבל ~a" x))  ; Hebrew error message
  (* x 2))
```

## Best Practices

### 1. Naming Conventions

#### Hebrew
- Use clear, descriptive Hebrew terms
- Prefer modern Hebrew programming terminology
- Use hyphens for compound words: `מבנה-נתונים`
- Consider both Ashkenazi and Sephardic pronunciations

#### Spanish
- Use standard Spanish programming terms
- Consider regional variations (Spain vs. Latin America)
- Use hyphens for compound words: `estructura-datos`

#### General
- Be consistent within your package
- Follow existing conventions in the target language
- Consider cultural context and technical terminology

### 2. Documentation

Document your localization choices:

```markdown
# Localization Notes

## Hebrew (he-IL)
- `function` → `פונקציה` (standard programming term)
- `data-structure` → `מבנה-נתונים` (compound with hyphen)
- `process` → `עבד` (verb form, common in Hebrew programming)

## Spanish (es-ES)
- `function` → `función` (standard term)
- `data-structure` → `estructura-datos` (compound with hyphen)
- `process` → `procesar` (infinitive form)
```

### 3. Testing

Create comprehensive tests for each locale:

```racket
;; tests/test-hebrew.rkt
#lang racket
(require rackunit
         "../locales/he-IL/main.rkt")

(test-case "Hebrew function aliases"
  (check-equal? (הפונקציה-שלי 5) 10)
  (check-equal? (פונקציה-אחרת "test") "TEST"))
```

### 4. Examples

Provide examples in each supported language:

```racket
;; examples/hebrew-example.rkt
#lang racket
(require "../locales/he-IL/main.rkt")

;; דוגמה לשימוש בחבילה בעברית
(תגדיר נתונים (רשימה 1 2 3 4 5))
(תגדיר תוצאה (הפונקציה-שלי (אחד נתונים)))
(הדפס "תוצאה: ~a\n" תוצאה)
```

## Advanced Features

### 1. Conditional Localization

Support multiple locales in a single module:

```racket
#lang racket
(require racket-localised/locale-tools)

(define current-locale (get-current-locale))

(define my-function
  (case current-locale
    [(he-IL) הפונקציה-שלי]
    [(es-ES) mi-función]
    [else my-function-en]))
```

### 2. Dynamic Alias Loading

Load aliases dynamically based on user preference:

```racket
#lang racket
(require racket-localised/alias-registry)

(define (load-locale locale-code)
  (case locale-code
    [(he-IL) (dynamic-require "locales/he-IL/core.rkt" #f)]
    [(es-ES) (dynamic-require "locales/es-ES/core.rkt" #f)]
    [else (void)]))

;; Usage
(load-locale 'he-IL)
```

### 3. Macro Localization

Localize your package's macros:

```racket
;; Original macro
(define-syntax-rule (with-data data body ...)
  (let ([current-data data])
    body ...))

;; Hebrew localized macro
(define-syntax-rule (עם-נתונים נתונים גוף ...)
  (let ([נתונים-נוכחיים נתונים])
    גוף ...))
```

## Integration with Build Tools

### 1. Makefile Integration

Add localization targets to your Makefile:

```makefile
# Test all localizations
test-locales:
	racket tests/test-hebrew.rkt
	racket tests/test-spanish.rkt
	racket tests/test-english.rkt

# Run examples in all languages
examples-locales:
	racket examples/hebrew-example.rkt
	racket examples/spanish-example.rkt
	racket examples/english-example.rkt

# Generate localization documentation
docs-locales:
	scribble docs/hebrew-guide.scrbl
	scribble docs/spanish-guide.scrbl
```

### 2. CI/CD Integration

Test localization in your CI pipeline:

```yaml
# .github/workflows/test.yml
name: Test Localizations
on: [push, pull_request]
jobs:
  test-locales:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - name: Install Racket
        uses: Bogdanp/setup-racket@v1.7
      - name: Install dependencies
        run: raco pkg install --deps search-auto
      - name: Test Hebrew localization
        run: racket tests/test-hebrew.rkt
      - name: Test Spanish localization
        run: racket tests/test-spanish.rkt
```

## Publishing Localized Packages

### 1. Package Info

Update your `info.rkt` to indicate localization support:

```racket
#lang info
(define collection "my-package")
(define deps '("base" "racket-localised"))
(define build-deps '("scribble-lib" "racket-doc"))
(define scribblings '(("scribblings/my-package.scrbl" ())))
(define pkg-desc "A localized Racket package supporting Hebrew and Spanish")
(define version "1.0")
(define pkg-authors '("Your Name"))

;; Localization metadata
(define locales '("en-US" "he-IL" "es-ES"))
(define localization-framework "racket-localised")
```

### 2. Documentation

Include localization information in your package documentation:

```scribble
#lang scribble/manual

@title{My Package}

@section{Localization Support}

This package supports multiple languages through the racket-localised framework:

@itemlist[
  @item{English (en-US): Standard interface}
  @item{Hebrew (he-IL): @racket[(require my-package/locales/he-IL/main)]}
  @item{Spanish (es-ES): @racket[(require my-package/locales/es-ES/main)]}
]

@subsection{Hebrew Example}
@racketblock[
  (require my-package/locales/he-IL/main)
  (הפונקציה-שלי 42)
]
```

## Migration Guide

### Adding Localization to Existing Packages

1. **Assess your API**: Identify public functions, structs, and macros
2. **Choose target languages**: Start with one additional language
3. **Create locale structure**: Add `locales/` directory
4. **Implement aliases**: Create localized versions of your API
5. **Add tests**: Ensure localized versions work correctly
6. **Update documentation**: Include localization examples
7. **Version bump**: Increment version to indicate new feature

### Backward Compatibility

Ensure your localization doesn't break existing code:

```racket
;; main.rkt - keep original exports
(provide my-function another-function)

;; locales/he-IL/main.rkt - add Hebrew exports
(provide הפונקציה-שלי פונקציה-אחרת
         ;; Also re-export originals for compatibility
         (all-from-out "../../main.rkt"))
```

## Community and Support

- **Join the racket-localised community** for translation help
- **Share your localization experiences** to help others
- **Contribute back** improvements to the framework
- **Document cultural considerations** for your target languages

## Examples Repository

Check out these example localized packages:

- `racket-localised-examples` - Comprehensive examples
- `math-hebrew` - Mathematical functions in Hebrew
- `web-spanish` - Web development tools in Spanish

Happy localizing! 🌍
