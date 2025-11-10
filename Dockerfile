# Stage 1: Build
FROM node:18-bullseye AS builder
WORKDIR /app

# Copy package files and install dependencies
COPY package.json package-lock.json ./
RUN npm install --silent

# Copy rest of the project and build
COPY . .
RUN npm run build

# Stage 2: Production image
FROM node:18-bullseye AS runner
WORKDIR /app

ENV NODE_ENV=production
ENV PORT=3000

# Copy built files and package.json
COPY --from=builder /app/package.json /app/package-lock.json ./
COPY --from=builder /app/.next ./.next
COPY --from=builder /app/public ./public
COPY --from=builder /app/next.config.ts ./next.config.ts

# Install production dependencies
RUN npm install --production --silent

# Run as non-root user
RUN addgroup --system appgroup && adduser --system appuser --ingroup appgroup
USER appuser

# Start the app binding to 0.0.0.0
CMD ["npm", "run", "start", "--", "-H", "0.0.0.0"]
