# バージョンは ../plane.helm-values.yaml の planeVersion と揃える
FROM artifacts.plane.so/makeplane/plane-frontend:v1.5.1

RUN sed -i -E 's/^([[:space:]]*events) 300$/\1 3000/' /etc/caddy/Caddyfile \
  && grep -qE '^[[:space:]]*events 3000$' /etc/caddy/Caddyfile \
  && caddy validate --config /etc/caddy/Caddyfile
