FROM ubuntu:24.04 AS db

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y mysql-server && rm -rf /var/lib/apt/lists/*

COPY db/init.sh /init.sh
RUN chmod +x /init.sh && mkdir -p /var/run/mysqld /var/lib/mysql && chown -R mysql:mysql /var/run/mysqld /var/lib/mysql

EXPOSE 3306

CMD ["/init.sh"]

FROM ubuntu:24.04 AS api

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y python3 python3-pip python3-venv && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY api/requirements.txt .
RUN python3 -m venv /venv && /venv/bin/pip install --no-cache-dir -r requirements.txt

COPY api/main.py .

EXPOSE 8000

CMD ["/venv/bin/uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]

FROM ubuntu:24.04 AS web

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y nginx && rm -rf /var/lib/apt/lists/* && rm -f /etc/nginx/sites-enabled/default /etc/nginx/sites-available/default

COPY web/nginx.conf /etc/nginx/sites-enabled/default
COPY web/build/ /build/

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
