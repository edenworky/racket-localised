# Extension Packages Guide

This guide explains how to create localization extension packages for existing Racket libraries that don't have built-in localization support.

## Overview

When you want to use an existing Racket package in your preferred language, but the package doesn't provide localization, you can create an extension package that provides localized aliases. This approach allows you to:

- Add localization to any existing package without modifying it
- Maintain compatibility with the original package
- Share your localization with the community
- Keep localizations up-to-date with package updates

## Quick Start

Let's say you want to create Hebrew aliases for the `data/queue` package:

1. **Create a new package**: `data-queue-hebrew`
2. **Add dependencies**: Original package + racket-localised
3. **Create localized aliases** for the package's functions
4. **Publish and share** your extension

## Detailed Implementation

### 1. Package Structure

Create your extension package with this structure:

```
data-queue-hebrew/
├── info.rkt                    # Package metadata
├── main.rkt                    # Main entry point with Hebrew aliases
├── core.rkt                    # Core functionality aliases
├── examples/
│   ├── basic-usage.rkt        # Hebrew examples
│   └── comparison.rkt         # Side-by-side comparison
├── tests/
│   └── test-hebrew-queue.rkt  # Tests for Hebrew aliases
├── docs/
│   └── README.md              # Usage documentation
└── scribblings/
    └── data-queue-hebrew.scrbl # Scribble documentation
```

### 2. Package Info

Create `info.rkt`:

```racket
#lang info

(define collection "data-queue-hebrew")
(define deps '("base" 
               "data-lib"           ; Original package
               "racket-localised"))  ; Localization framework
(define build-deps '("scribble-lib" "racket-doc" "data-doc"))
(define scribblings '(("scribblings/data-queue-hebrew.scrbl" ())))

(define pkg-desc "Hebrew localization for data/queue")
(define version "1.0")
(define pkg-authors '("Your Name"))
(define pkg-source-url "https://github.com/yourusername/data-queue-hebrew")

;; Extension metadata
(define extends-package "data-lib")
(define target-locale "he-IL")
(define localization-framework "racket-localised")
```

### 3. Main Module

Create `main.rkt`:

```racket
#lang racket

;; Hebrew localization for data/queue
(require racket-localised/locales/he-IL/core
         racket-localised/alias-registry
         data/queue)

;; Register function aliases for better tooling support
(register-function-alias 'make-queue 'he-IL 'צור-תור)
(register-function-alias 'enqueue 'he-IL 'הכנס-לתור)
(register-function-alias 'dequeue 'he-IL 'הוצא-מתור)
(register-function-alias 'queue-empty? 'he-IL 'תור-ריק?)
(register-function-alias 'queue-length 'he-IL 'אורך-תור)
(register-function-alias 'queue->list 'he-IL 'תור->רשימה)
(register-function-alias 'list->queue 'he-IL 'רשימה->תור)

;; Provide Hebrew aliases
(provide צור-תור
         הכנס-לתור
         הוצא-מתור
         תור-ריק?
         אורך-תור
         תור->רשימה
         רשימה->תור
         ;; Also re-export original functions for compatibility
         (all-from-out data/queue))

;; Define Hebrew function aliases
(תגדיר צור-תור make-queue)
(תגדיר הכנס-לתור enqueue)
(תגדיר הוצא-מתור dequeue)
(תגדיר תור-ריק? queue-empty?)
(תגדיר אורך-תור queue-length)
(תגדיר תור->רשימה queue->list)
(תגדיר רשימה->תור list->queue)
```

### 4. Examples

Create `examples/basic-usage.rkt`:

```racket
#lang racket

;; דוגמה לשימוש בתור בעברית
(require "../main.rkt")

(הדפס "=== דוגמה לשימוש בתור בעברית ===\n\n")

;; יצירת תור חדש
(תגדיר התור (צור-תור))
(הדפס "נוצר תור חדש\n")
(הדפס "התור ריק? ~a\n" (תור-ריק? התור))

;; הכנסת איברים לתור
(הדפס "\nהכנסת איברים לתור:\n")
(תגדיר איברים '("ראשון" "שני" "שלישי" "רביעי"))
(for ([איבר איברים])
  (הכנס-לתור התור איבר)
  (הדפס "הוכנס: ~a (אורך תור: ~a)\n" איבר (אורך-תור התור)))

;; הוצאת איברים מהתור
(הדפס "\nהוצאת איברים מהתור:\n")
(while (not (תור-ריק? התור))
  (תגדיר איבר (הוצא-מתור התור))
  (הדפס "הוצא: ~a (אורך תור: ~a)\n" איבר (אורך-תור התור)))

;; המרה מרשימה לתור ובחזרה
(הדפס "\nהמרה מרשימה לתור:\n")
(תגדיר רשימה '(1 2 3 4 5))
(תגדיר תור-מרשימה (רשימה->תור רשימה))
(הדפס "רשימה מקורית: ~a\n" רשימה)
(הדפס "תור מהרשימה: ~a\n" (תור->רשימה תור-מרשימה))

(הדפס "\n=== הדוגמה הושלמה ===\n")
```

Create `examples/comparison.rkt`:

```racket
#lang racket

;; השוואה בין השימוש באנגלית לעברית
(require data/queue
         "../main.rkt")

(הדפס "=== השוואה: אנגלית מול עברית ===\n\n")

;; אנגלית
(הדפס "אנגלית:\n")
(define english-queue (make-queue))
(enqueue english-queue "hello")
(enqueue english-queue "world")
(printf "Length: ~a\n" (queue-length english-queue))
(printf "Dequeue: ~a\n" (dequeue english-queue))

;; עברית
(הדפס "\nעברית:\n")
(תגדיר תור-עברי (צור-תור))
(הכנס-לתור תור-עברי "שלום")
(הכנס-לתור תור-עברי "עולם")
(הדפס "אורך: ~a\n" (אורך-תור תור-עברי))
(הדפס "הוצא: ~a\n" (הוצא-מתור תור-עברי))

(הדפס "\nשני הגישות עובדות באותו אופן!\n")
```

### 5. Testing

Create `tests/test-hebrew-queue.rkt`:

```racket
#lang racket

(require rackunit
         "../main.rkt")

(printf "=== בדיקות לתור עברי ===\n")

(test-case "יצירת תור"
  (תגדיר תור (צור-תור))
  (check-true (תור-ריק? תור))
  (check-equal? (אורך-תור תור) 0))

(test-case "הכנסה והוצאה"
  (תגדיר תור (צור-תור))
  (הכנס-לתור תור "איבר1")
  (הכנס-לתור תור "איבר2")
  (check-equal? (אורך-תור תור) 2)
  (check-false (תור-ריק? תור))
  (check-equal? (הוצא-מתור תור) "איבר1")
  (check-equal? (אורך-תור תור) 1))

(test-case "המרות"
  (תגדיר רשימה '(1 2 3))
  (תגדיר תור (רשימה->תור רשימה))
  (check-equal? (תור->רשימה תור) רשימה))

(test-case "תאימות עם המקור"
  ;; ודא שהפונקציות המקוריות עדיין זמינות
  (תגדיר תור (make-queue))
  (enqueue תור "test")
  (check-equal? (dequeue תור) "test"))

(printf "כל הבדיקות עברו בהצלחה!\n")
```

## Advanced Patterns

### 1. Struct Localization

If the original package defines structs:

```racket
;; For a package that defines (struct point (x y))
(require racket-localised/alias-registry
         original-package)

;; Register struct aliases
(register-struct-alias 'point 'he-IL 'נקודה)
(register-field-alias 'point 'x 'he-IL 'x)
(register-field-alias 'point 'y 'he-IL 'y)

;; Create Hebrew struct alias
(תגדיר־מבנה (נקודה x y) #:locale he-IL)

;; Provide conversion functions
(תגדיר (point->נקודה p)
  (נקודה (point-x p) (point-y p)))

(תגדיר (נקודה->point נ)
  (point (נקודה-x נ) (נקודה-y נ)))
```

### 2. Macro Localization

For packages with macros:

```racket
;; Original: (with-timeout seconds body ...)
;; Hebrew: (עם-פסק-זמן שניות גוף ...)

(require (for-syntax racket/base))

(define-syntax עם-פסק-זמן
  (syntax-rules ()
    [(עם-פסק-זמן שניות גוף ...)
     (with-timeout שניות גוף ...)]))
```

### 3. Error Message Localization

Wrap functions to provide Hebrew error messages:

```racket
(תגדיר (הוצא-מתור-בטוח תור)
  (אם (תור-ריק? תור)
      (שגיאה "לא ניתן להוציא איבר מתור ריק")
      (הוצא-מתור תור)))
```

### 4. Documentation Strings

Add Hebrew documentation:

```racket
(provide (contract-out
          [צור-תור (-> queue?)]
          [הכנס-לתור (-> queue? any/c void?)]
          [הוצא-מתור (-> (and/c queue? (not/c queue-empty?)) any/c)]))

;; Hebrew documentation
(define צור-תור
  (procedure-rename 
   make-queue
   'צור-תור
   "יוצר תור חדש וריק"))
```

## CLI Tool for Extension Generation

Let me enhance the CLI to support extension package generation:

```racket
;; In cli.rkt - add extension generation command
(define (generate-extension-package original-package target-locale)
  (define package-name (format "~a-~a" original-package target-locale))
  (printf "Generating extension package: ~a\n" package-name)
  
  ;; Create directory structure
  (make-directory package-name)
  (make-directory (build-path package-name "examples"))
  (make-directory (build-path package-name "tests"))
  (make-directory (build-path package-name "docs"))
  
  ;; Generate template files
  (generate-info-rkt package-name original-package target-locale)
  (generate-main-rkt package-name original-package target-locale)
  (generate-example-rkt package-name target-locale)
  (generate-test-rkt package-name target-locale)
  
  (printf "Extension package ~a generated successfully!\n" package-name)
  (printf "Next steps:\n")
  (printf "1. cd ~a\n" package-name)
  (printf "2. Edit main.rkt to add your function aliases\n")
  (printf "3. Run racket tests/test-*.rkt to verify\n")
  (printf "4. Add examples and documentation\n"))
```

## Publishing Guidelines

### 1. Naming Convention

Use this naming pattern:
- `[original-package]-[locale]` (e.g., `data-queue-hebrew`)
- `[original-package]-[language]` (e.g., `web-server-spanish`)
- `[original-package]-loc-[locale]` (e.g., `math-loc-he-IL`)

### 2. Package Description

Be clear about what your package does:

```racket
(define pkg-desc "Hebrew localization extension for data/queue - provides Hebrew aliases for queue operations")
```

### 3. Dependencies

Always specify the exact version range you support:

```racket
(define deps '("base" 
               ["data-lib" "1.0" "2.0")  ; Version range
               "racket-localised"))
```

### 4. Documentation

Include comprehensive documentation:

```markdown
# data-queue-hebrew

Hebrew localization for Racket's `data/queue` package.

## Installation

```bash
raco pkg install data-queue-hebrew
```

## Usage

```racket
#lang racket
(require data-queue-hebrew)

(תגדיר תור (צור-תור))
(הכנס-לתור תור "שלום")
(הדפס "~a\n" (הוצא-מתור תור))
```

## Function Reference

| English | Hebrew | Description |
|---------|--------|-------------|
| `make-queue` | `צור-תור` | Create new queue |
| `enqueue` | `הכנס-לתור` | Add item to queue |
| `dequeue` | `הוצא-מתור` | Remove item from queue |
```

## Community Patterns

### 1. Collaborative Translation

Create issues for translation discussions:

```markdown
# Translation Discussion: data/queue Hebrew Terms

Please discuss the best Hebrew translations for these terms:

- `queue` → `תור` vs `תור-המתנה` vs `רשימת-המתנה`
- `enqueue` → `הכנס-לתור` vs `הוסף-לתור`
- `dequeue` → `הוצא-מתור` vs `הסר-מתור`

Consider:
- Technical accuracy
- Common usage in Hebrew programming
- Clarity for beginners
```

### 2. Version Tracking

Keep your extension in sync with the original:

```racket
;; In info.rkt
(define original-package-version "1.5")
(define extension-version "1.0")
(define version (format "~a-ext~a" original-package-version extension-version))
```

### 3. Automated Testing

Test against multiple versions of the original package:

```yaml
# .github/workflows/test.yml
strategy:
  matrix:
    original-version: ["1.0", "1.1", "1.2"]
steps:
  - name: Install specific version
    run: raco pkg install --deps search-auto data-lib@${{ matrix.original-version }}
```

## Examples of Extension Packages

Here are some example extension packages you could create:

### 1. `web-server-hebrew`
Hebrew aliases for web server functions:
- `serve/servlet` → `הגש-סרבלט`
- `request-uri` → `כתובת-בקשה`
- `response/xexpr` → `תגובה/ביטוי-x`

### 2. `math-spanish`
Spanish aliases for math functions:
- `sin` → `seno`
- `cos` → `coseno`
- `sqrt` → `raíz-cuadrada`

### 3. `db-french`
French aliases for database operations:
- `query-exec` → `exécuter-requête`
- `query-rows` → `lignes-requête`
- `disconnect` → `déconnecter`

## Maintenance and Updates

### 1. Monitoring Original Package

Set up notifications for updates to the original package:

```bash
# GitHub CLI
gh repo view racket/data --watch
```

### 2. Automated Compatibility Checks

Create scripts to test compatibility:

```racket
;; check-compatibility.rkt
(require original-package
         my-extension-package)

(define (test-compatibility)
  (printf "Testing compatibility...\n")
  ;; Test that all aliases work
  ;; Test that new functions are detected
  ;; Report any issues
  )
```

### 3. Community Coordination

- Join the racket-localised community
- Coordinate with other extension authors
- Share translation standards and conventions

## Getting Help

- **racket-localised issues**: For framework questions
- **Package-specific issues**: For your extension package
- **Translation discussions**: Community forums and chat
- **Technical support**: Racket community channels

Happy extending! 🚀
