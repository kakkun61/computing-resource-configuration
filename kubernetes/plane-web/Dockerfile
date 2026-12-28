# バージョン（-custom.* を除いた部分）は ../plane.helm-values.yaml の planeVersion と揃える
FROM ghcr.io/kakkun61/plane-frontend:v1.5.1-custom.2

RUN sed -i -E 's/^([[:space:]]*events) 300$/\1 3000/' /etc/caddy/Caddyfile \
  && grep -qE '^[[:space:]]*events 3000$' /etc/caddy/Caddyfile \
  && caddy validate --config /etc/caddy/Caddyfile
