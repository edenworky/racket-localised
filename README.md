# racket-localized

A localized aliasing framework for Racket core forms and libraries, enabling language-localized `#lang` variants.

## Features

- Core form localization: `define`, `define-values`, `struct`, `match`, `lambda`, `if`, `else`, etc.
- Localized error messages and docstrings.
- Locale-specific aliasing for packages (e.g. `rebellion`).
- Example locales: Hebrew (`he-IL`) and UK English (`en-UK`).
- CLI tool for scaffolding new locales.
- Example usage files for quick testing.

## Usage

Install the package locally:

```bash
raco pkg install ./racket-localized
```

Use localized languages:

```racket
#lang racket-he-IL
(להגדיר x 5)
(הצג x)
```

Or UK English:

```racket
#lang racket-en-UK
(definir colour "Grey")
(displayln colour)
```

Publishing to GitHub

```bash
cd racket-localized
git init
git add .
git commit -m "Initial commit for racket-localized"
git remote add origin https://github.com/yourusername/racket-localized.git
git push -u origin master
```

Then others can install with:

```bash
raco pkg install https://github.com/yourusername/racket-localized.git
```

---

Enjoy localized Racket! 🎉
