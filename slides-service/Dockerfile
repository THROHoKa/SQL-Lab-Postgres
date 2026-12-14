FROM node:24-bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends git ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && install -d -o node -g node /var/lib/lecture-slides \
    && install -o node -g node /dev/null /var/lib/lecture-slides/.volume
WORKDIR /app
COPY server.cjs store.cjs viewer-route.cjs ./
USER node
EXPOSE 8090
CMD ["node", "server.cjs"]
