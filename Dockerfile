FROM node:24-alpine
RUN apk add --no-cache python3 py3-openpyxl
WORKDIR /app
COPY package.json ./
COPY scripts/ scripts/
COPY worker/ worker/
COPY web/ web/
COPY seed/ seed/
RUN node scripts/embed.mjs && mkdir /data && chown node:node /data
USER node
ENV PORT=8080 DATA_DIR=/data
VOLUME /data
EXPOSE 8080
CMD ["node","scripts/server.mjs"]
