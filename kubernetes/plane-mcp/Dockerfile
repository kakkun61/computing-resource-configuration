FROM ghcr.io/sigbit/mcp-auth-proxy:v2.12.0

COPY requirements.txt /tmp/requirements.txt

RUN pip3 install --no-cache-dir --break-system-packages -r /tmp/requirements.txt

CMD ["plane-mcp-server", "stdio"]
