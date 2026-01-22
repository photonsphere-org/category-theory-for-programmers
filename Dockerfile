FROM texlive/texlive:latest

WORKDIR /book

# Install STIX Two fonts and fontconfig
RUN apt-get update && apt-get install -y --no-install-recommends \
    fonts-stix \
    fontconfig \
    && fc-cache -fv \
    && rm -rf /var/lib/apt/lists/*

# Install pandoc from GitHub release
RUN curl -L https://github.com/jgm/pandoc/releases/download/3.1.13/pandoc-3.1.13-linux-amd64.tar.gz | tar xz --strip-components=1 -C /usr/local && \
    mkdir -p /usr/local/man/man1 && \
    mv pandoc.1 /usr/local/man/man1/ && \
    mv pandoc-lua-filter.1 /usr/local/man/man1/ 2>/dev/null || true

# Copy source files as root first
COPY . .

# Create build directory with proper permissions and change ownership
RUN mkdir -p build && chown -R 1000:1000 build 2>/dev/null || true

# Build the book as the user with uid 1000
USER 1000
RUN mkdir -p build
RUN make

CMD ["/bin/bash"]
