#!/usr/bin/env bash
# Задание 3. Запись в memcached ключей с TTL=5 и проверка их удаления.
# Требуется netcat: на Debian/Ubuntu — `sudo apt install -y netcat-openbsd`
# Запуск:  bash scripts/memcached-ttl.sh

set -euo pipefail

HOST="${HOST:-127.0.0.1}"
PORT="${PORT:-11211}"

echo "Записываем 3 ключа c TTL=5 секунд"
{
    printf 'set key1 0 5 6\r\nhello1\r\n'
    printf 'set key2 0 5 6\r\nhello2\r\n'
    printf 'set key3 0 5 6\r\nhello3\r\n'
    printf 'quit\r\n'
} | nc -w 2 "$HOST" "$PORT"

echo
echo "Сразу читаем ключи (должны быть на месте)"
printf 'get key1 key2 key3\r\nquit\r\n' | nc -w 2 "$HOST" "$PORT"

echo
echo "Ждём 6 секунд (TTL=5)"
sleep 6

echo "Читаем повторно (ключей быть не должно)"
printf 'get key1 key2 key3\r\nquit\r\n' | nc -w 2 "$HOST" "$PORT"
echo "Готово. Если строки 'VALUE ...' выше отсутствуют — ключи удалены по TTL"
