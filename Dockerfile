
# Dependencias de desarrollo
FROM node:22-bookworm-slim AS development-dependencies

WORKDIR /app

RUN apt-get update && apt-get install -y python3 make g++ \
    && rm -rf /var/lib/apt/lists/*

COPY package*.json ./

RUN npm_config_build_from_source=true npm ci


# Construcción de NestJS
FROM node:22-bookworm-slim AS build

WORKDIR /app

COPY package*.json ./
COPY --from=development-dependencies /app/node_modules ./node_modules
COPY . .

RUN npm run build


# Desarrollo
FROM node:22-bookworm-slim AS development

WORKDIR /app

COPY package*.json ./

COPY --from=development-dependencies /app/node_modules ./node_modules

COPY . .

EXPOSE 3000

CMD ["npm", "run", "start:dev"]
