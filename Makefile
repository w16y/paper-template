# Makefile for building research bulletin papers
# Usage: make [target] [INPUT=file.md] [REFERENCE_DOC=file.docx] [TIMESTAMP=false]

# Default input file
INPUT ?= b-thesis-template.md

# Word reference document
REFERENCE_DOC ?= config/_b-thesis-template.docx

# Output configuration
OUTPUT_NAME = $(basename $(INPUT))
ifeq ($(TIMESTAMP),false)
  OUTPUT_FILE = $(OUTPUT_DIR)/$(OUTPUT_NAME).docx
else
  TIMESTAMP_VALUE = $(shell date +%Y%m%d_%H%M%S)
  OUTPUT_FILE = $(OUTPUT_DIR)/$(OUTPUT_NAME)_$(TIMESTAMP_VALUE).docx
endif
OUTPUT_DIR = output

# Pandoc configuration
PANDOC_FLAGS = \
	--filter pandoc-crossref \
	--citeproc \
	--reference-doc=$(REFERENCE_DOC) \
	--lua-filter=config/_toc-inject.lua \
	--lua-filter=config/_pagebreak.lua \
	--lua-filter=config/_table.lua \
	--lua-filter=config/_figure.lua \
	--lua-filter=config/_refs.lua \
	--bibliography=cite.yaml \
	--csl=config/_ieee.csl \
	--metadata-file=config/_output.yaml \
	--number-sections

# Docker configuration
DOCKER_IMAGE = pandoc/core:latest
DOCKER_RUN = docker run --rm -v "$(shell pwd):/data" -w /data $(DOCKER_IMAGE)

# Default target
.PHONY: all
all: build

# Build the document (using Docker)
.PHONY: build
build:
	@echo "Building $(INPUT)..."
	@mkdir -p $(OUTPUT_DIR)
	$(DOCKER_RUN) $(INPUT) $(PANDOC_FLAGS) -o "$(OUTPUT_FILE)"
	@echo "Output: $(OUTPUT_FILE)"


# Clean output directory
.PHONY: clean
clean:
	@echo "Cleaning output directory..."
	@rm -rf $(OUTPUT_DIR)/*

# Show help
.PHONY: help
help:
	@echo "Usage: make [target] [INPUT=file.md] [REFERENCE_DOC=file.docx] [TIMESTAMP=false]"
	@echo ""
	@echo "Targets:"
	@echo "  build  - Build DOCX (default)"
	@echo "  clean  - Clean output directory"
	@echo "  help   - Show this help message"
	@echo ""
	@echo "Examples:"
	@echo "  make                         # Build with timestamp"
	@echo "  make TIMESTAMP=false         # Build without timestamp"
	@echo "  make INPUT=paper.md          # Build specific file"
	@echo "  make INPUT=kiyou-template.md REFERENCE_DOC=config/_hinagata-horizontal-ja.docx  # Build kiyou"
	@echo ""
	@echo "Note: All builds use Docker (pandoc/core:latest)"
