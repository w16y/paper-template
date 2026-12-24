# Makefile for building the thesis
# Usage: make [target] [INPUT=file.md] [TIMESTAMP=false]

# Default input file
INPUT ?= b-thesis.md

# Output configuration
OUTPUT_NAME = $(basename $(INPUT))
ifeq ($(TIMESTAMP),false)
  OUTPUT_FILE = $(OUTPUT_DIR)/$(OUTPUT_NAME).docx
else
  TIMESTAMP_VALUE := $(shell date +%Y%m%d_%H%M%S)
  OUTPUT_FILE = $(OUTPUT_DIR)/$(OUTPUT_NAME)_$(TIMESTAMP_VALUE).docx
endif
OUTPUT_DIR = output

# The reference docx of Pandoc, zipped from the XML files in config/reference before each build
REFERENCE_DOC = tmp/reference.docx

# Pandoc configuration
# --fail-if-warnings: a missing image or an unclosed ::: is only a warning in Pandoc
PANDOC_FLAGS = \
	--fail-if-warnings \
	--filter pandoc-crossref \
	--citeproc \
	--reference-doc=$(REFERENCE_DOC) \
	--template=config/_template.openxml \
	--lua-filter=config/_check.lua \
	--lua-filter=config/_cover.lua \
	--lua-filter=config/_pagebreak.lua \
	--lua-filter=config/_table.lua \
	--lua-filter=config/_code.lua \
	--lua-filter=config/_figure.lua \
	--lua-filter=config/_refs.lua \
	--lua-filter=config/_math.lua \
	--lua-filter=config/_heading.lua \
	--lua-filter=config/_toc-inject.lua \
	--csl=config/_ieee.csl \
	--metadata-file=config/_output.yaml

# Default target
.PHONY: all
all: build

# The tools come from the dev container. Outside it (no pandoc in PATH), the commands run in
# a container of the same image, built from .devcontainer/Dockerfile (cached after the first build),
# as the host user so that the output is not owned by root on Linux
ifeq ($(shell command -v pandoc),)
  IMAGE = docker build -q -t paper-template .devcontainer >/dev/null
  RUN = docker run --rm --user "$$(id -u):$$(id -g)" -v "$(CURDIR)":/work -w /work paper-template
endif

# Build the document, then rewrite the docx where Pandoc fixes the output
.PHONY: build
build:
	@echo "Building $(INPUT)..."
	@mkdir -p $(OUTPUT_DIR) $(dir $(REFERENCE_DOC))
	@$(IMAGE)
	@rm -f $(REFERENCE_DOC)
	@$(RUN) sh -c 'cd config/reference && zip -q -r -D -X ../../$(REFERENCE_DOC) word -x "*.DS_Store"'
	$(RUN) pandoc $(INPUT) $(PANDOC_FLAGS) -o "$(OUTPUT_FILE)"
	@$(RUN) sh config/_postprocess.sh "$(OUTPUT_FILE)"
	@echo "Output: $(OUTPUT_FILE)"


# Build the docx, then export it as PDF with Microsoft Word (macOS only)
# Word runs on the Mac, so this target stops in the dev container, where osascript does not exist
.PHONY: pdf
ifeq ($(shell command -v osascript),)
pdf:
	@echo "pdfの書き出しは、MacのWordを使うので、Dev Containerの中では実行できません。" >&2
	@echo "フォルダーをMacで直接開いたVS Codeのウィンドウか、Macのターミナルで実行してください。" >&2
	@exit 1
else
pdf: build
	@osascript config/_pdf.applescript "$(CURDIR)/$(OUTPUT_FILE)"
endif

# Check the built docx against docs/thesis-format-spec.md, and that mistakes in the text stop the build
.PHONY: test
test:
	@$(MAKE) build TIMESTAMP=false INPUT=b-thesis-samples.md
	$(RUN) python3 -m unittest discover -s tests

# Clean output directory
.PHONY: clean
clean:
	@echo "Cleaning output directory..."
	@rm -rf $(OUTPUT_DIR)/*

# Show help
.PHONY: help
help:
	@echo "Usage: make [target] [INPUT=file.md] [TIMESTAMP=false]"
	@echo ""
	@echo "Targets:"
	@echo "  build  - Build DOCX (default)"
	@echo "  pdf    - Build DOCX and export it as PDF with Microsoft Word (macOS only)"
	@echo "  test   - Build the sample and check the DOCX against the format specification"
	@echo "  clean  - Clean output directory"
	@echo "  help   - Show this help message"
	@echo ""
	@echo "Examples:"
	@echo "  make                         # Build with timestamp"
	@echo "  make TIMESTAMP=false         # Build without timestamp"
	@echo "  make INPUT=file.md           # Build specific file"
	@echo "  make pdf                     # Build DOCX and PDF with timestamp (macOS only)"
	@echo ""
	@echo "Note: Outside the dev container, the build runs in Docker (the image of .devcontainer/Dockerfile)"
