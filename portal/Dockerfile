FROM node:24-bookworm-slim
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev --ignore-scripts
COPY *.cjs ./
COPY public ./public
USER node
EXPOSE 8080
CMD ["node", "server.cjs"]
