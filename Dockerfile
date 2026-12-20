# pot.cbl -> ferrobol (a COBOL compiler in Rust) -> Cranelift -> one native Linux binary
# The pinned commit is the head of cobolverse/ferrobol#25 (the native backend on byte
# storage, with C calls), which builds on #21-#24, until those merge.
FROM rust:1-slim-trixie AS build
RUN apt-get update \
 && apt-get install -y --no-install-recommends git ca-certificates \
 && rm -rf /var/lib/apt/lists/*
ARG FERROBOL_REV=6aba32ee31e040bd87d2f3ca5bd05ddab89dc671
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
