# Contributing New Localizations

This guide explains how to contribute new language localizations to the racket-localised project.

## Overview

The racket-localised project provides a framework for localizing Racket programming constructs into different languages. Currently, we support English and Hebrew, and we welcome contributions for additional languages.

## Project Structure

```
racket-localised/
├── locales/
│   ├── en-US/
│   │   └── core.rkt          # English locale (reference)
│   ├── he-IL/
│   │   └── core.rkt          # Hebrew locale
│   └── [your-locale]/
│       └── core.rkt          # Your new locale
├── examples/
│   ├── basic-syntax.rkt      # Multi-language examples
│   └── [language]-*.rkt      # Language-specific examples
└── tests/
    └── test-*.rkt            # Test files
```

## Step-by-Step Guide

### 1. Choose Your Locale Code

Use standard locale codes (ISO 639-1 language + ISO 3166-1 country):
- `es-ES` for Spanish (Spain)
- `fr-FR` for French (France)
- `de-DE` for German (Germany)
- `ja-JP` for Japanese (Japan)
- `zh-CN` for Chinese (Simplified)
- etc.

### 2. Create the Locale Directory

```bash
mkdir locales/[your-locale]
```

### 3. Create the Core Locale File

Create `locales/[your-locale]/core.rkt` based on the Hebrew template:

```racket
#lang racket
(require "../../racket-localised-core.rkt"
         "../../racket-localised-struct.rkt")

(provide [your-define-alias]
         [your-define-values-alias]
         [your-define-struct-alias]
         [your-match-alias]
         [your-lambda-alias]
         [your-module-alias]
         [your-error-alias]
         [your-require-alias]
         [your-if-alias]
         ;; Built-in function aliases
         [your-printf-alias]
         [your-map-alias]
         [your-filter-alias]
         ;; ... add more as needed
         )

;; Core localized macros
(define-syntax-rule ([your-define-alias] . args) (define-loc . args))
(define-syntax-rule ([your-define-values-alias] . args) (define-values-loc . args))
(define-syntax-rule ([your-define-struct-alias] . args) (define-struct-loc . args))
(define-syntax-rule ([your-match-alias] . args) (match-loc . args))
(define-syntax-rule ([your-lambda-alias] . args) (lambda-loc . args))
(define-syntax-rule ([your-module-alias] . args) (module-loc . args))
(define-syntax-rule ([your-error-alias] . args) (error-loc . args))
(define-syntax-rule ([your-require-alias] . args) (require-loc . args))
(define-syntax-rule ([your-if-alias] . args) (if . args))

;; Built-in function aliases
(define [your-printf-alias] printf)
(define [your-map-alias] map)
(define [your-filter-alias] filter)
;; ... add more function aliases
```

### 4. Translation Guidelines

#### Core Keywords
Translate these essential Racket keywords:
- `define` → your language's "define/declare"
- `lambda` → your language's "function"
- `match` → your language's "match/case"
- `struct` → your language's "structure/record"
- `require` → your language's "require/import"
- `if` → your language's "if"
- `error` → your language's "error"

#### Built-in Functions
Translate common Racket functions:
- `printf` → your language's "print"
- `map` → your language's "map/apply"
- `filter` → your language's "filter/select"
- `length` → your language's "length/size"
- `first`, `second`, `third` → your language's ordinals
- `append` → your language's "append/join"
- `reverse` → your language's "reverse"

#### Naming Conventions
- Use clear, intuitive names in your language
- Maintain consistency with your language's programming terminology
- Consider existing programming language translations in your language
- Use hyphens (-) to separate words in multi-word identifiers

### 5. Add Module Name Translations

Update `racket-localised-core.rkt` to include your language's module names:

```racket
;; In the translate-hebrew-module-name function, add your translations
(define-for-syntax (translate-[your-language]-module-name module-name)
  (define translations
    (hash "[your-racket]/[your-file]" "racket/file"
          "[your-racket]/[your-path]" "racket/path"
          ;; ... add more module translations
          ))
  (hash-ref translations module-name module-name))
```

### 6. Create Examples

Create language-specific examples in the `examples/` directory:

#### `examples/[language]-builtins.rkt`
A comprehensive example showing all localized features in your language.

#### `examples/[language]-modules.rkt`
An example demonstrating module name aliasing in your language.

### 7. Add Tests

Create or extend test files to include your language:

```racket
;; In tests/test-comprehensive.rkt or create tests/test-[language].rkt
(test-case "[Your Language] basic functionality"
  (check-equal? ([your-define-alias] x 5) (void))
  ;; ... add more tests
  )
```

### 8. Update Documentation

Update the main README.md to include your language:

```markdown
### Built-in Locales

- **English (en-US, en-UK)**: Standard Racket syntax
- **Hebrew (he-IL)**: Hebrew keywords and error messages
- **[Your Language] ([your-locale])**: [Description]
```

## Example: Spanish Localization

Here's a partial example for Spanish (es-ES):

```racket
#lang racket
(require "../../racket-localised-core.rkt"
         "../../racket-localised-struct.rkt")

(provide definir
         definir-valores
         definir-estructura
         coincidir
         función
         crear-módulo
         error-es
         requerir
         si
         ;; Built-in function aliases
         imprimir
         mapear
         filtrar)

;; Core localized macros
(define-syntax-rule (definir . args) (define-loc . args))
(define-syntax-rule (definir-valores . args) (define-values-loc . args))
(define-syntax-rule (definir-estructura . args) (define-struct-loc . args))
(define-syntax-rule (coincidir . args) (match-loc . args))
(define-syntax-rule (función . args) (lambda-loc . args))
(define-syntax-rule (crear-módulo . args) (module-loc . args))
(define-syntax-rule (error-es . args) (error-loc . args))
(define-syntax-rule (requerir . args) (require-loc . args))
(define-syntax-rule (si . args) (if . args))

;; Built-in function aliases
(define imprimir printf)
(define mapear map)
(define filtrar filter)
```

## Testing Your Localization

1. **Run existing tests**: `racket run-tests.rkt all`
2. **Test your examples**: `racket examples/[language]-builtins.rkt`
3. **Create comprehensive tests** for your language features

## Submission Process

1. **Fork the repository**
2. **Create a feature branch**: `git checkout -b add-[language]-localization`
3. **Implement your localization** following this guide
4. **Test thoroughly** with various examples
5. **Update documentation** including README.md
6. **Submit a pull request** with:
   - Clear description of the language added
   - Examples demonstrating the localization
   - Any cultural or linguistic considerations
   - Test results

## Quality Guidelines

### Completeness
- Implement all core keywords
- Provide aliases for common built-in functions
- Include module name translations
- Create comprehensive examples

### Consistency
- Use consistent naming conventions
- Follow your language's programming terminology
- Maintain the same level of functionality as existing locales

### Documentation
- Comment your code in the target language
- Provide clear examples
- Document any language-specific considerations

## Getting Help

- **Open an issue** for questions about localization
- **Join discussions** about terminology choices
- **Ask for review** of your translations before submitting

## Language-Specific Considerations

### Right-to-Left Languages (Arabic, Hebrew, etc.)
- Ensure proper text direction in comments
- Consider identifier ordering in complex expressions
- Test with RTL-aware editors

### Logographic Languages (Chinese, Japanese)
- Consider character width in formatting
- Balance between traditional and simplified characters
- Think about input method compatibility

### Agglutinative Languages (Turkish, Finnish, etc.)
- Consider compound word formation
- Think about case systems if applicable
- Balance verbosity vs. clarity

## Future Enhancements

We're working on:
- **Automated translation tools** for common patterns
- **Locale-specific error messages** with cultural context
- **IDE integration** for localized syntax highlighting
- **Package localization framework** for third-party packages

Thank you for contributing to making Racket accessible in your language! 🌍
