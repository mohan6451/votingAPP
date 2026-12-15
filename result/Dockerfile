# Stage-1
FROM node:26.15.0-alpine3.25 AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev --cache /tmp/.npm && rm -rf /tmp/.npm



# stage-2
FROM alpine:3.25
RUN apk add --no-cache nodejs tini curl && \
    rm -rf /usr/local/lib/node_modules/npm /usr/local/bin/npm /usr/local/bin/npx /opt/yarn* /usr/local/bin/yarn /usr/local/bin/yarnpkg && \
    addgroup -S voter && adduser -S voter -G voter
WORKDIR /app
COPY --from=build --chown=voter:voter /app/node_modules ./node_modules
COPY package.json server.js ./
COPY views ./views

EXPOSE 3000
ENV PORT=3000

LABEL project="voting_app" \
      component="result" \
      createdBy="mohan"


USER voter
ENTRYPOINT ["/sbin/tini", "--"]
CMD ["node", "server.js"]


# FROM node:18-slim

# # add curl for healthcheck
# RUN apt-get update && \
#     apt-get install -y --no-install-recommends curl tini && \
#     rm -rf /var/lib/apt/lists/*

# WORKDIR /usr/local/app

# # have nodemon available for local dev use (file watching)
# RUN npm install -g nodemon

# COPY package*.json ./

# RUN npm ci && \
#  npm cache clean --force && \
#  mv /usr/local/app/node_modules /node_modules

# COPY . .

# ENV PORT=80
# EXPOSE 80

# ENTRYPOINT ["/usr/bin/tini", "--"]
# CMD ["node", "server.js"]

