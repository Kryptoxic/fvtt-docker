# Node.js 26 is the version recommended for Foundry VTT V14 (V13 does not run on Node.js 24+)
FROM node:26-trixie-slim

# tini runs as PID 1 so that `docker stop` reaches Foundry and it can shut down cleanly
RUN apt-get update && \
    apt-get install -y --no-install-recommends tini unzip && \
    rm -rf /var/lib/apt/lists/* && \
    deluser node && \
    adduser --disabled-password --comment "" fvtt && \
    mkdir -p /opt/foundryvtt/resources/app /data/foundryvtt && \
    chown -R fvtt:fvtt /opt/foundryvtt /data/foundryvtt

COPY --chown=fvtt:fvtt --chmod=755 run-server.sh /opt/foundryvtt/

USER fvtt
VOLUME /data/foundryvtt
VOLUME /host
VOLUME /opt/foundryvtt/resources/app
EXPOSE 30000

ENTRYPOINT ["/usr/bin/tini", "--", "/opt/foundryvtt/run-server.sh"]
