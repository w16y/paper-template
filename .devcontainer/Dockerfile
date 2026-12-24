# The build environment: pandoc and pandoc-crossref of the same version.
# Bump PANDOC_VERSION to update both: pandoc-crossref is taken from the pandoc/core image of that version,
# so it is always built against the matching pandoc.
ARG PANDOC_VERSION=3.14

FROM pandoc/core:${PANDOC_VERSION} AS pandoc

# Debian rather than the Alpine-based pandoc/core: VS Code Dev Containers support Alpine on x86-64 only.
FROM mcr.microsoft.com/devcontainers/base:debian
ARG PANDOC_VERSION
ARG TARGETARCH

# pandoc's .deb is a static build; pandoc-crossref in pandoc/core is a static binary too.
# librsvg2-bin provides rsvg-convert, which pandoc uses to embed SVG figures in DOCX.
# python3 runs the tests.
RUN curl -fsSL -o /tmp/pandoc.deb \
      "https://github.com/jgm/pandoc/releases/download/${PANDOC_VERSION}/pandoc-${PANDOC_VERSION}-1-${TARGETARCH}.deb" \
 && apt-get update \
 && apt-get install -y --no-install-recommends /tmp/pandoc.deb make librsvg2-bin python3 \
 && rm -rf /tmp/pandoc.deb /var/lib/apt/lists/*
COPY --from=pandoc /usr/local/bin/pandoc-crossref /usr/local/bin/pandoc-crossref
