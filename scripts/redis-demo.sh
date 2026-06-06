#!/usr/bin/env bash
# Задание 4 и 5*. Запись/чтение ключей в Redis + инкремент.
# Запуск:  bash scripts/redis-demo.sh

set -euo pipefail

REDIS="docker exec -i hw-redis redis-cli"

echo "Задание 4. Пишем ключи в Redis"
$REDIS SET name "Igor"
$REDIS SET city "Moscow"
$REDIS SET course "SFLT"
$REDIS SET key5 5

echo
echo "Достаём все ключи через KEYS * + GET"
for k in $($REDIS KEYS '*'); do
    val=$($REDIS GET "$k")
    printf '%-10s = %s\n' "$k" "$val"
done

echo
echo "Задание 5*. INCRBY key5 5 — увеличиваем число с 5 до 10"
$REDIS GET key5
$REDIS INCRBY key5 5
echo -n "Итоговое значение key5 = "
$REDIS GET key5
