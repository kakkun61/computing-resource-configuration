FROM ghcr.io/sigbit/mcp-auth-proxy:2.11.5

COPY requirements.txt /tmp/requirements.txt

RUN pip3 install --no-cache-dir --break-system-packages -r /tmp/requirements.txt

CMD ["plane-mcp-server", "stdio"]
