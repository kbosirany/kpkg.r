# Image of the self-test of r-image (see
# .github/workflows/test-image.yaml): R from rocker, and the build argument
# REMOTES_SHA as the packages use it.
FROM rocker/r-ver:latest
ARG REMOTES_SHA
RUN echo "REMOTES_SHA: ${REMOTES_SHA}"
