# syntax=docker/dockerfile:1

ARG BASE_TAG=0.1.0
ARG BASE_REF=ghcr.io/naoyoshinori/towaflow-base:${BASE_TAG}
FROM ${BASE_REF}

USER root

RUN curl -fsSL -o /tmp/agy-install.sh https://antigravity.google/cli/install.sh \
    && bash /tmp/agy-install.sh --dir /usr/local/bin \
    && rm -f /tmp/agy-install.sh \
    && test -x /usr/local/bin/agy

USER towaflow
