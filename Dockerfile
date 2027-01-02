FROM node:22-bookworm-slim AS build
WORKDIR /app
COPY package.json package-lock.json ./
COPY scripts ./scripts
# The chess site keeps its own 2 MB copy of Stockfish; the 200 MB package stays in this stage.
RUN npm ci --ignore-scripts && node scripts/build-zx80.js && node scripts/build-chess.js && rm -rf node_modules/stockfish

FROM node:22-bookworm-slim
WORKDIR /app
COPY --from=build /app ./
COPY *.js ./
# Rooms, when they are kept on a volume (DATA_DIR) rather than in a bucket.
RUN mkdir /data && chown node:node /data
USER node
ENV PORT=8080
CMD ["node","server.js"]
