FROM node:20-bullseye

RUN apt-get update && apt-get install -y --no-install-recommends \
    nginx cron sqlite3 ca-certificates curl && \
    rm -rf /var/lib/apt/lists/*

RUN groupadd -r logwriters \
 && useradd -r -g logwriters xp_logger \
 && useradd -r -g logwriters xp_anon \
 && touch /var/log/xp_access.log /var/log/xp_anonymizer.log \
 && chown root:logwriters /var/log/xp_access.log /var/log/xp_anonymizer.log \
 && chmod 660 /var/log/xp_access.log /var/log/xp_anonymizer.log

RUN mkdir -p /srv/api /var/lib/sprint4os /var/log/nginx
WORKDIR /srv/api

COPY api/package.json /srv/api/package.json
RUN npm install

COPY api/index.js /srv/api/index.js

COPY nginx.conf /etc/nginx/nginx.conf

COPY anonymize.sh /usr/local/bin/anonymize.sh
RUN chmod +x /usr/local/bin/anonymize.sh

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

RUN echo "*/15 * * * * xp_anon /usr/local/bin/anonymize.sh >> /var/log/xp_anonymizer.log 2>&1" > /etc/cron.d/sprint4os-anon \
    && chmod 0644 /etc/cron.d/sprint4os-anon \
    && crontab /etc/cron.d/sprint4os-anon


EXPOSE 80

VOLUME ["/var/lib/sprint4os"]

CMD ["/entrypoint.sh"]
