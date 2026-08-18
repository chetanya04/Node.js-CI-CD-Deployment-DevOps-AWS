# Stage 1: Build stage
FROM node:18-alpine AS builder

WORKDIR /build

COPY package*.json ./
RUN npm install

COPY . .

RUN npm run build




# Stage 2: Runner stage
FROM node:18-alpine AS runner

WORKDIR /app

COPY --from=builder /build/package*.json ./
COPY --from=builder /build/node_modules ./node_modules/
COPY --from=builder /build/dist ./dist/

CMD [ "npm", "start" ]
