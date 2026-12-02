# Build xray-core from source so the vulnerable
# github.com/pion/dtls/v3 dependency can be patched (CVE-2026-135388:
# v3.1.5 -> v3.1.13). The prebuilt ghcr.io/xtls/xray-core:latest image
# (v26.11.9, and even xray-core main) still bundles dtls v3.1.5, so no
# released image passes Komuta's critical-vulnerability scan.
FROM golang:1.27-alpine AS builder
RUN apk add --no-cache git ca-certificates
WORKDIR /src
RUN git clone --depth 1 --branch v26.11.9 https://github.com/XTLS/Xray-core.git .
RUN go get github.com/pion/dtls/v3@v3.1.13
RUN CGO_ENABLED=0 go build -trimpath -ldflags "-s -w" -o /usr/local/bin/xray ./main

FROM alpine:latest
RUN apk add --no-cache ca-certificates
COPY --from=builder /usr/local/bin/xray /usr/local/bin/xray
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
CMD ["/entrypoint.sh"]
