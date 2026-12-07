#!/bin/bash

docker buildx build \
    --platform linux/amd64,linux/arm64 \
    -t ferilagi/webserver:php8.4.28_node26.14.0 \
    -t ferilagi/webserver:latest \
    --push .