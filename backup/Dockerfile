FROM postgres:16

RUN apt-get update && apt-get install -y --no-install-recommends cron curl ca-certificates && rm -rf /var/lib/apt/lists/*
RUN curl -fsSLo /usr/local/bin/mc https://dl.min.io/client/mc/release/linux-amd64/mc && chmod +x /usr/local/bin/mc

WORKDIR /app

COPY backup/entrypoint.sh /app/entrypoint.sh
COPY backup/run-backup.sh /app/run-backup.sh

RUN chmod +x /app/entrypoint.sh /app/run-backup.sh

ENTRYPOINT ["/app/entrypoint.sh"]