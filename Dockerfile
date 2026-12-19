FROM node:26-alpine

# tini forwards SIGTERM to node for clean shutdowns
RUN apk add --no-cache tini unzip && \
    deluser node && \
    adduser -D fvtt && \
    mkdir -p /opt/foundryvtt/resources/app /data/foundryvtt && \
    chown -R fvtt:fvtt /opt/foundryvtt /data/foundryvtt

COPY --chown=fvtt:fvtt --chmod=755 run-server.sh /opt/foundryvtt/

USER fvtt
VOLUME /data/foundryvtt
VOLUME /host
VOLUME /opt/foundryvtt/resources/app
EXPOSE 30000

ENTRYPOINT ["/sbin/tini", "--", "/opt/foundryvtt/run-server.sh"]
