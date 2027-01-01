FROM node:22-bookworm-slim
WORKDIR /app
COPY package.json package-lock.json ./
COPY scripts ./scripts
# The chess site keeps its own 2 MB copy of Stockfish; drop the 200 MB package in the same layer.
RUN npm ci --ignore-scripts && node scripts/build-zx80.js && node scripts/build-chess.js && rm -rf node_modules/stockfish
COPY server.js catalog.js chess-accounts.js ./
USER node
ENV PORT=8080
CMD ["node","server.js"]
