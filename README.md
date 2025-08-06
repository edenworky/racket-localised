# racket-localised

A Racket library that provides localized programming constructs, allowing developers to write Racket code using keywords and identifiers in their native language while maintaining full compatibility with standard Racket.

## Features

- **Localized Syntax Macros**: Use familiar programming constructs (`define`, `match`, `lambda`, etc.) with localized error messages
- **Struct Localization**: Define structs with localized names and field names across different locales
- **Alias Registry**: Manage mappings between canonical and localized identifiers
- **Pattern Matching**: Localized pattern matching with `localised-match`
- **Multi-locale Support**: Built-in support for English, Hebrew, and extensible to other languages
- **JSON Configuration**: Import/export alias configurations
- **Locale Tools**: Utilities for creating and managing locale configurations

## Installation

```bash
# Clone the repository
git clone https://github.com/edenworky/racket-localised.git
cd racket-localised

# Install as a local package
raco pkg install

# Or run examples directly
racket examples/usage.rkt
```

## Quick Start

```racket
#lang racket

(require racket-localised
         racket-localised/alias-registry
         racket-localised/racket-localised-match)

;; Register aliases for Hebrew
(register-struct-alias 'user 'he-IL 'משתמש)
(register-field-alias 'user 'name 'he-IL 'שם)
(register-field-alias 'user 'email 'he-IL 'אימייל)

;; Define struct in English
(define-struct-loc (user name email) #:locale en-US)
(define alice (user "Alice" "alice@example.com"))

;; Define equivalent struct in Hebrew (using shorter alias)
(struct-loc (משתמש שם אימייל) #:locale he-IL)
(define מרים (משתמש "מרים" "miriam@example.com"))

;; Both work with their respective locales
(printf "English: ~a\n" (user-name alice))
(printf "Hebrew: ~a\n" (משתמש-שם מרים))
```

### Fully Localized Hebrew Example

```racket
#lang racket

;; Use Hebrew locale with built-in function aliases
(require "../locales/he-IL/core.rkt")

;; All Hebrew - keywords, built-ins, and user code
(הדפס "שלום עולם!\n")

(תגדיר מספרים '(1 2 3 4 5))
(תגדיר ריבועים (מפה (פונקציה (מ) (* מ מ)) מספרים))
(תגדיר זוגיים (סנן זוגי? מספרים))

(הדפס "מספרים: ~a\n" מספרים)
(הדפס "ריבועים: ~a\n" ריבועים)
(הדפס "זוגיים: ~a\n" זוגיים)
```

### Function Aliases from Other Namespaces

```racket
#lang racket

(require racket-localised/alias-registry
         "../locales/he-IL/core.rkt"
         racket/file)

;; Register Hebrew aliases for file functions
(register-function-alias 'file-exists? 'he-IL 'קובץ-קיים?)
(register-function-alias 'file->string 'he-IL 'קובץ->מחרוזת)

;; Define Hebrew aliases
(תגדיר קובץ-קיים? file-exists?)
(תגדיר קובץ->מחרוזת file->string)

;; Use with Hebrew names
(אם (קובץ-קיים? "myfile.txt")
    (הדפס "תוכן: ~a\n" (קובץ->מחרוזת "myfile.txt"))
    (הדפס "הקובץ לא קיים\n"))
```

## Core Components

### 1. Localized Syntax (`racket-localised-core.rkt`)

Provides localized versions of core Racket constructs:

- `define-loc` - Localized `define` with Hebrew error messages
- `define-values-loc` - Localized `define-values`
- `match-loc` - Localized `match`
- `lambda-loc` - Localized `lambda`
- `module-loc` - Localized `module`
- `error-loc` - Localized `error`

### 2. Struct Localization (`racket-localised-struct.rkt`)

```racket
;; Define a struct with locale registration
(define-struct-loc (person name age) #:locale en-US)
(define-struct-loc (אדם שם גיל) #:locale he-IL)
```

### 3. Alias Registry (`alias-registry.rkt`)

Manages mappings between canonical and localized names:

```racket
;; Register struct aliases
(register-struct-alias 'person 'he-IL 'אדם)
(register-field-alias 'person 'name 'he-IL 'שם)

;; Query aliases
(struct-name-for-locale 'person 'he-IL)  ; => 'אדם
(field-name-for-locale 'person 'name 'he-IL)  ; => 'שם
```

### 4. Localized Pattern Matching (`racket-localised-match.rkt`)

```racket
(localised-match 'he-IL person-instance
  [(אדם שם גיל)
   (printf "Name: ~a, Age: ~a\n" שם גיל)])
```

### 5. Locale Tools (`locale-tools.rkt`)

Utilities for managing locales:

```racket
;; Create new locale directory structure
(create-locale "es-ES" 'definir 'definir-valores)

;; Export/import alias configurations
(export-aliases-to-json "aliases.json")
(import-aliases-from-json "aliases.json")
```

## Locale Support

### Built-in Locales

- **English (en-US, en-UK)**: Standard Racket syntax
- **Hebrew (he-IL)**: Hebrew keywords and error messages

### Locale Files Structure

```
locales/
├── en-US/
│   └── core.rkt
├── he-IL/
│   └── core.rkt
└── ...
```

Each locale provides localized versions of core constructs:

```racket
;; locales/he-IL/core.rkt
#lang racket
(require "../../racket-localised.rkt")

(provide תגדיר תגדיר־ערכים תגדיר־מבנה לפי פונקציה צור־מודולה שגיאה)

(define תגדיר define-loc)
(define תגדיר־ערכים define-values-loc)
; ... etc
```

## JSON Configuration

Export and import alias configurations:

```json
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
      },
      "email": {
        "he-IL": "אימייל",
        "en-US": "email"
      }
    }
  }
}
```

## Examples

The library includes comprehensive examples organized by category:

- **`examples/basic-syntax.rkt`** - Core localized syntax macros
- **`examples/struct-localization.rkt`** - Multi-locale struct definitions
- **`examples/cross-locale-composition.rkt`** - Functions composed across different locales
- **`examples/hebrew-builtins.rkt`** - Fully Hebrew example with builtin function aliases
- **`examples/namespace-aliases.rkt`** - Hebrew aliases for functions from other namespaces
- **`examples/usage.rkt`** - Original comprehensive example

```bash
# Run all examples
racket run-tests.rkt examples

# Run specific example
racket examples/basic-syntax.rkt
racket examples/hebrew-builtins.rkt
racket examples/namespace-aliases.rkt
```

## Testing

Comprehensive test suite with cross-locale composition testing:

```bash
# Run all tests and examples
racket run-tests.rkt all

# Run just tests
racket run-tests.rkt coverage

# Run specific test
racket run-tests.rkt test tests/test-cross-locale-composition.rkt

# Available test files:
# - tests/test-alias-registry.rkt
# - tests/test-locale-tools.rkt  
# - tests/test-comprehensive.rkt
# - tests/test-cross-locale-composition.rkt
```

## Code Coverage

Generate comprehensive coverage reports:

```bash
# Generate all coverage formats
racket coverage.rkt all

# Generate specific formats
racket coverage.rkt html       # HTML report
racket coverage.rkt lcov       # LCOV format
racket coverage.rkt coveralls  # Coveralls format
racket coverage.rkt summary    # Text summary

# View HTML coverage report
open coverage/index.html
```

## Documentation

Build and view the complete API documentation:

```bash
# Build Scribble documentation
make docs

# View documentation
open doc/racket-localised.html
```

The documentation includes:
- Complete API reference with examples
- Detailed usage guides
- Cross-locale composition patterns
- JSON configuration format
- CLI tools reference

## Build System

Use the Makefile for common tasks:

```bash
make help      # Show all available targets
make test      # Run all tests
make examples  # Run all examples  
make coverage  # Generate coverage reports
make docs      # Build documentation
make all       # Run everything
make clean     # Clean generated files
```

## CLI Tools

```bash
# Show CLI help
racket cli.rkt help

# Register aliases
racket cli.rkt register-struct user he-IL משתמש
racket cli.rkt register-field user name he-IL שם

# Create new locale
racket cli.rkt create-locale es-ES definir definir-valores

# Export/import configurations
racket cli.rkt export-aliases aliases.json
racket cli.rkt import-aliases aliases.json
```

## Architecture Notes

### Current Implementation

The current implementation provides:
- ✅ Localized syntax macros with error messages
- ✅ Struct definition with locale registration
- ✅ Alias registry for name mappings
- ✅ Localized pattern matching
- ✅ JSON import/export of configurations
- ✅ Locale management tools

### Future Enhancements

Advanced cross-locale aliasing (using Hebrew names with English-defined structs) would require more sophisticated macro techniques or a different architectural approach involving:
- Compile-time code generation
- Module-level alias injection
- Or a custom reader/expander

## Contributing

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

Apache-2.0 OR MIT
