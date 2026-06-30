В корне проекта выполнить docker compose up -d --build

После запуска приложение будет доступно по адресу http://localhost:8080

Docker Compose запускает сервисы:

app — Laravel-приложение на PHP-FPM
nginx — web-сервер, доступен на порту 8080
mariadb-master — база данных для записи
mariadb-slave — база данных для чтения
replication-setup — служебный контейнер для настройки репликации

Контейнер replication-setup запускается после старта баз данных, настраивает репликацию mariadb-master -> mariadb-slave и завершает работу