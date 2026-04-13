FROM --platform=$BUILDPLATFORM golang:1.24-alpine AS builder

ARG TARGETARCH
ARG BUILDPLATFORM

WORKDIR /src
COPY . .

RUN GOOS=linux GOARCH=${TARGETARCH} CGO_ENABLED=0 go build -mod vendor \
    -ldflags "-X main.Branch=fix/iam-endpoint-env-var -X main.Revision=$(git rev-parse --short HEAD) -X main.Version=2.7.2-patched" \
    -o /tempo ./cmd/tempo

FROM alpine:3.21

RUN apk --no-cache add ca-certificates && \
    addgroup -g 10001 -S tempo && \
    adduser -u 10001 -S tempo -G tempo && \
    mkdir -p /var/tempo -m 0700 && \
    chown -R tempo:tempo /var/tempo

COPY --from=builder /tempo /tempo

USER 10001:10001

ENTRYPOINT ["/tempo"]
