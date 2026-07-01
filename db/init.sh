#!/bin/bash
set -e

mkdir -p /var/run/mysqld
chown -R mysql:mysql /var/run/mysqld /var/lib/mysql

if [ ! -d "/var/lib/mysql/mysql" ]; then
    mysqld --initialize-insecure --user=mysql --datadir=/var/lib/mysql
fi

mysqld --user=mysql --datadir=/var/lib/mysql --bind-address=0.0.0.0 &
MYSQL_PID=$!

until mysqladmin ping -uroot --silent; do
    sleep 2
done

mysql -uroot <<'SQL'
CREATE DATABASE IF NOT EXISTS tarefas;
CREATE USER IF NOT EXISTS 'admin'@'%' IDENTIFIED BY 'senha123';
ALTER USER 'admin'@'%' IDENTIFIED BY 'senha123';
GRANT ALL PRIVILEGES ON tarefas.* TO 'admin'@'%';
FLUSH PRIVILEGES;
USE tarefas;
CREATE TABLE IF NOT EXISTS tarefas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(255)
);
INSERT INTO tarefas (titulo)
SELECT 'Tarefa inicial criada pelo MySQL'
WHERE NOT EXISTS (SELECT 1 FROM tarefas);
SQL

mysqladmin -uroot shutdown
wait "$MYSQL_PID" || true

exec mysqld --user=mysql --datadir=/var/lib/mysql --bind-address=0.0.0.0
