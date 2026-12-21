# The Rakazo release this template runs. Bump it together with .rock8cloud/blueprint.json.
FROM ghcr.io/elie222/rakazo/app:v0.38.0

USER root
RUN apt-get update \
  && apt-get install -y --no-install-recommends tini \
  && rm -rf /var/lib/apt/lists/* \
  && install -d -m 750 -o node -g node /data
# Rakazo's single-container start script, vendored from the same release tag.
COPY --chmod=755 vendor/rakazo/infra/railway/start.sh infra/railway/start.sh
COPY --chmod=755 rock8cloud/start.sh rock8cloud/start.sh

# Never root at runtime: the vendored script skips its gosu step for a non-root user.
USER node
ENV DATA_DIR=/data
EXPOSE 5173
ENTRYPOINT ["/usr/bin/tini", "-g", "--"]
CMD ["bash", "rock8cloud/start.sh"]
