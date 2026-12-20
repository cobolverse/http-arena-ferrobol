# pot.cbl -> ferrobol (a COBOL compiler in Rust) -> Cranelift -> one native Linux binary
# The pinned commit is the head of cobolverse/ferrobol#25 (the native backend on byte
# storage, with C calls), which builds on #21-#24, until those merge.
FROM rust:1-slim-trixie AS build
RUN apt-get update \
 && apt-get install -y --no-install-recommends git ca-certificates \
 && rm -rf /var/lib/apt/lists/*
ARG FERROBOL_REV=74cc3815c0e407cc1a2b0e9412c377de0931be51
RUN git clone -q https://github.com/cobolverse/ferrobol /ferrobol \
 && git -C /ferrobol checkout -q $FERROBOL_REV \
 && RUSTUP_TOOLCHAIN=stable cargo build -q --release --manifest-path /ferrobol/Cargo.toml
WORKDIR /src
COPY pot.cbl .
# --native writes pot.exe (an ELF program on Linux, linked by cc)
RUN /ferrobol/target/release/ferrobol pot.cbl --native --no-run

FROM debian:trixie-slim
COPY --from=build /src/pot.exe /pot
EXPOSE 8080
CMD ["/pot"]
