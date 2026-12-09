# Letta App Server for Railway: a token is mandatory, state and workspace share
# the one volume Railway allows per service, and the OpenAI-compatible API is on.
#
# Letta publishes no rolling tag (ghcr.io/letta-ai/letta-code has exact 0.x.y
# tags and latest), so the default below is the 0.34 line (a 0.x project's
# breaking line is its minor) and the scheduled build resolves the newest
# 0.34.z release and passes it as LETTA_VERSION. To build by hand:
#   docker build --build-arg LETTA_VERSION=0.34.98 .
ARG LETTA_VERSION=0.34

# upstream: letta-ai/letta-code
FROM ghcr.io/letta-ai/letta-code:${LETTA_VERSION}

COPY --chmod=755 start-letta-app-server.sh /usr/local/bin/start-letta-app-server

ENV LETTA_BACKEND=local \
    PORT=4500

# The base image sets WORKDIR /workspace; the script links /workspace into the
# volume at start, so the container must not start inside it.
WORKDIR /

EXPOSE 4500

CMD ["/usr/local/bin/start-letta-app-server"]
