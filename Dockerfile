FROM golang:1.17-bullseye AS build

WORKDIR /api-gateway

COPY . .
RUN go mod download && CGO_ENABLED=0 make all

FROM debian:bullseye

WORKDIR /api-gateway

# Static Go binary (CGO_ENABLED=0) needs no build-essential; apt steps dropped to
# avoid Debian-mirror 404s. CA bundle for outbound TLS is copied from the build stage.
COPY --from=build /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt
COPY --from=build ./api-gateway/bin/ .
COPY graph/member/*.graphql ./graph/member/
COPY scripts/start.sh .

ARG PORT=8080
EXPOSE ${PORT}
CMD ["./start.sh"]
