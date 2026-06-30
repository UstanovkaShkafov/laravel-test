#!/bin/sh

set -e

until mariadb -h mariadb-master -uroot -proot_password -e "SELECT 1" >/dev/null 2>&1; do
  sleep 2
done

until mariadb -h mariadb-slave -uroot -proot_password -e "SELECT 1" >/dev/null 2>&1; do
  sleep 2
done

mariadb -h mariadb-master -uroot -proot_password -e "CREATE USER IF NOT EXISTS 'repl'@'%' IDENTIFIED BY 'repl_password'; GRANT REPLICATION SLAVE ON *.* TO 'repl'@'%'; FLUSH PRIVILEGES;"

MASTER_STATUS=$(mariadb -h mariadb-master -uroot -proot_password -e "SHOW MASTER STATUS\G")
MASTER_LOG_FILE=$(echo "$MASTER_STATUS" | awk '/File:/ {print $2}')
MASTER_LOG_POS=$(echo "$MASTER_STATUS" | awk '/Position:/ {print $2}')

mariadb -h mariadb-slave -uroot -proot_password -e "STOP SLAVE; CHANGE MASTER TO MASTER_HOST='mariadb-master', MASTER_USER='repl', MASTER_PASSWORD='repl_password', MASTER_LOG_FILE='$MASTER_LOG_FILE', MASTER_LOG_POS=$MASTER_LOG_POS; START SLAVE;"

mariadb -h mariadb-slave -uroot -proot_password -e "SHOW SLAVE STATUS\G"