# pot.cbl -> ferrobol (a COBOL compiler in Rust: bytecode VM, Cranelift native backend)
# ferrobol's native backend writes Windows executables only, so the pot runs on its VM.
# The pinned commit is the head of cobolverse/ferrobol#23 (CALL of C functions, on top
# of #21 byte storage and #22 statements) until those merge.
FROM rust:1-slim-trixie AS build
RUN apt-get update \
 && apt-get install -y --no-install-recommends git ca-certificates \
 && rm -rf /var/lib/apt/lists/*
ARG FERROBOL_REV=fcdec4ca5c171db8b1cee87c820f1889afedf142
RUN git clone -q https://github.com/cobolverse/ferrobol /ferrobol \
 && git -C /ferrobol checkout -q $FERROBOL_REV \
 && RUSTUP_TOOLCHAIN=stable cargo build -q --release --manifest-path /ferrobol/Cargo.toml
WORKDIR /src
COPY pot.cbl .
# compile only (disassemble), so an unsupported feature fails the build
RUN /ferrobol/target/release/ferrobol pot.cbl --asm > /dev/null

FROM debian:trixie-slim
COPY --from=build /ferrobol/target/release/ferrobol /usr/local/bin/ferrobol
COPY --from=build /src/pot.cbl /pot.cbl
EXPOSE 8080
CMD ["ferrobol", "/pot.cbl"]
