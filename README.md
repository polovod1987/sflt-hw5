# Домашнее задание к занятию «Кеширование Redis / Memcached»

Студент: Страхов Игорь

## Структура

```
module-2-cache/
├── docker-compose.yml          # memcached + redis
├── scripts/
│   ├── memcached-ttl.sh        # задание 3
│   └── redis-demo.sh           # задания 4 и 5*
└── img/                        # скриншоты выполнения
```

Перед выполнением заданий поднял оба сервиса в Docker:

```bash
docker compose up -d
```

## Задание 1. Кеширование

Кеширование — это хранение часто запрашиваемых данных в быстром
промежуточном слое (RAM) между приложением и медленным первоисточником
(БД, диск, внешний API). Примеры проблем, которые оно решает:

1. Высокая нагрузка на БД — повторяющиеся `SELECT` уходят в кеш и не
   доходят до СУБД, снижаются IOPS, разгружаются индексы.
2. Большое время ответа — чтение из Redis/Memcached занимает десятки
   микросекунд против миллисекунд у диска и десятков миллисекунд у
   удалённой БД.
3. Дорогие вычисления — результаты тяжёлых отчётов и агрегаций
   кешируются, чтобы не пересчитывать их каждый раз.
4. Дорогие или лимитированные внешние вызовы — ответы платных API
   (геокодер, курсы валют) кешируются на TTL.
5. Сглаживание пиков нагрузки — кеш «впитывает» всплески запросов и
   защищает БД от перегрузки.
6. Хранение сессий, rate-limit счётчиков и распределённых блокировок —
   типовые задачи Redis.
7. Снижение стоимости инфраструктуры — меньше реплик БД, дешевле
   облачный счёт.

## Задание 2. Memcached

Установил и запустил memcached. По требованию задания проверил сервис через
`systemctl status memcached` в Linux/systemd-окружении:

```bash
docker exec hw-memcached-systemd systemctl status memcached --no-pager
```

Также для выполнения практических команд поднял memcached в Docker Compose
по конфигурации из [docker-compose.yml](docker-compose.yml):

```bash
docker compose ps memcached
printf 'stats\r\nquit\r\n' | nc -w 2 127.0.0.1 11211 | head
```

![Задание 2](img/task2-memcached-status.png)

## Задание 3. Удаление по TTL в Memcached

Запустил скрипт [scripts/memcached-ttl.sh](scripts/memcached-ttl.sh):
он записывает три ключа с `TTL=5`, читает их сразу (memcached возвращает
`VALUE …`), ждёт 6 секунд и читает повторно — на втором чтении
возвращается только `END`, то есть ключи удалены по TTL.

```bash
bash scripts/memcached-ttl.sh
```

![Задание 3](img/task3-memcached-ttl.png)

## Задание 4. Запись данных в Redis

Записал несколько ключей через `redis-cli` и достал их обратно:

```bash
docker exec -it hw-redis redis-cli
127.0.0.1:6379> SET name "Igor"
OK
127.0.0.1:6379> SET city "Moscow"
OK
127.0.0.1:6379> SET course "SFLT"
OK
127.0.0.1:6379> KEYS *
1) "name"
2) "city"
3) "course"
127.0.0.1:6379> MGET name city course
1) "Igor"
2) "Moscow"
3) "SFLT"
```

Те же действия автоматизированы в [scripts/redis-demo.sh](scripts/redis-demo.sh).

![Задание 4](img/task4-redis-keys.png)

## Задание 5*. Работа с числами в Redis

```bash
docker exec -it hw-redis redis-cli
127.0.0.1:6379> SET key5 5
OK
127.0.0.1:6379> GET key5
"5"
127.0.0.1:6379> INCRBY key5 5
(integer) 10
127.0.0.1:6379> GET key5
"10"
```

![Задание 5](img/task5-redis-incr.png)
