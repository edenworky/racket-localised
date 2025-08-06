# Makefile for racket-localised

.PHONY: help test examples coverage docs clean install

# Default target
help:
	@echo "racket-localised Build System"
	@echo ""
	@echo "Available targets:"
	@echo "  test        - Run all tests"
	@echo "  examples    - Run all examples"
	@echo "  coverage    - Generate coverage reports"
	@echo "  docs        - Build Scribble documentation"
	@echo "  install     - Install package locally"
	@echo "  clean       - Clean generated files"
	@echo "  all         - Run tests, examples, coverage, and build docs"

# Run all tests
test:
	@echo "Running tests..."
	racket run-tests.rkt coverage

# Run examples
examples:
	@echo "Running examples..."
	racket run-tests.rkt examples

# Generate coverage reports (requires cover package)
coverage:
	@echo "Generating coverage reports..."
	@if command -v racket >/dev/null 2>&1; then \
		if racket -e "(require cover)" 2>/dev/null; then \
			racket coverage.rkt all; \
		else \
			echo "Installing cover package..."; \
			raco pkg install --auto cover; \
			racket coverage.rkt all; \
		fi \
	else \
		echo "Racket not found. Please install Racket first."; \
		exit 1; \
	fi

# Build Scribble documentation
docs:
	@echo "Building documentation..."
	@mkdir -p doc
	scribble --html --dest doc scribblings/racket-localised.scrbl
	@echo "Documentation built in doc/"

# Install package locally
install:
	@echo "Installing racket-localised package..."
	raco pkg install --auto

# Clean generated files
clean:
	@echo "Cleaning generated files..."
	@rm -rf coverage/
	@rm -rf doc/
	@rm -rf compiled/
	@find . -name "*.dep" -delete
	@find . -name "*~" -delete

# Run everything
all: test examples coverage docs
	@echo ""
	@echo "✅ All tasks completed successfully!"
	@echo ""
	@echo "Generated files:"
	@echo "  - Coverage reports: coverage/"
	@echo "  - Documentation: doc/"
	@echo ""
	@echo "To view coverage: open coverage/index.html"
	@echo "To view docs: open doc/racket-localised.html"

# Development helpers
dev-setup:
	@echo "Setting up development environment..."
	raco pkg install --auto cover scribble-lib racket-doc
	@echo "Development dependencies installed!"

# Check if all dependencies are available
check-deps:
	@echo "Checking dependencies..."
	@racket -e "(require rackunit)" && echo "✓ rackunit available" || echo "✗ rackunit missing"
	@racket -e "(require cover)" && echo "✓ cover available" || echo "✗ cover missing (run: raco pkg install cover)"
	@racket -e "(require scribble/manual)" && echo "✓ scribble available" || echo "✗ scribble missing"
	@echo "Dependency check complete"
