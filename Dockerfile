FROM node:24-alpine
RUN apk add --no-cache python3 py3-openpyxl su-exec
WORKDIR /app
COPY package.json ./
COPY scripts/ scripts/
COPY worker/ worker/
COPY web/ web/
COPY seed/ seed/
RUN node scripts/embed.mjs && mkdir /data && chown node:node /data
ENV PORT=8080 DATA_DIR=/data
VOLUME /data
EXPOSE 8080
# Railway mounts its persistent volume at runtime, sometimes with root ownership.
# Fix only the dedicated mount directory, then drop privileges before starting Node.
ENTRYPOINT ["/bin/sh","-c","chown node:node /data && chmod 700 /data && exec su-exec node:node \"$@\"","web49"]
CMD ["node","scripts/server.mjs"]
