# web-v4/Dockerfile
# check=skip=SecretsUsedInArgOrEnv
FROM oven/bun:1.4.5-slim AS build

# SvelteKit validates env vars at build time via defineEnvVars, so a value has
# to exist. Only API_URL matters then; the cookie secret is set at runtime.
ARG API_URL

ENV API_URL=$API_URL
ENV CLIENT_SECRET="unused-at-build-time"

WORKDIR /app

COPY package.json bun.lock* ./
RUN bun install --frozen-lockfile

# Generate SvelteKit types
RUN bun run prepare

# Copy source and build
COPY . .
RUN bun run build

FROM oven/bun:1.4.5-slim

ENV NODE_ENV=production

WORKDIR /app

# Install production-only dependencies for the runtime image.
COPY package.json bun.lock* ./
RUN bun install --production --frozen-lockfile

COPY --from=build /app/build ./build

EXPOSE 3000

CMD ["bun", "build/index.js"]
