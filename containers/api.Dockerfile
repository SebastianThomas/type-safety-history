FROM rust:1.100-slim-bookworm AS build
WORKDIR /src
COPY Cargo.toml Cargo.lock ./
COPY crates ./crates
COPY migrations ./migrations
RUN cargo build --release --locked

FROM debian:bookworm-slim
COPY --from=build /src/target/release/type-safety-history-api /usr/local/bin/api
# reqwest verifies HTTPS with the system certificates, which this base image lacks
COPY --from=build /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/
COPY fixtures /app/fixtures
WORKDIR /app
USER 10001
EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/api"]

