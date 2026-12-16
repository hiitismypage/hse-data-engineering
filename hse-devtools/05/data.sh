#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
rm -rf data reports clean
mkdir -p data/archive/2026-10
cd data

cat > orders.csv <<'END'
order_id,customer_id,product_id,amount,status,order_date
1001,C001,P01,1500, Paid ,2026-11-01
1002,C002,P02,,paid,2026-11-01
1003,NULL,P01,700,PAID,2026-11-02
1004,C003,P03,2300,shipped,2026-11-02
1004,C003,P03,2300,shipped,2026-11-02
1005,C004,P02,980,Cancelled,2026-11-03
1005,C005,P02,990,cancelled,2026-11-03
1006,C001,,450,N/A,2026-11-04
1007,C002,P04,3100,  Shipped,2026-11-05
1008,C006,P01,1500,paid,NULL
END

cat > customers.csv <<'END'
customer_id,name,email,country,phone
C001,Ivan Petrov, Ivan.Petrov@Mail.RU ,russia,+79001112233
C002,Anna  Smirnova,anna@example.com,RU,N/A
C003,Petr Ivanov,PETR@EXAMPLE.COM,Russia,null
C004,Maria Lee,maria@example.com,kz,+77001234567
C005,Oleg Kim,,Kazakhstan,NA
C006,Nina Popova,nina@example.com, russia ,
C001,Ivan Petrov,ivan.petrov@mail.ru,Russia,+79001112233
END

cat > products.csv <<'END'
product_id,name,,price,name
P01,USB cable,,500,USB cable
P02,Keyboard,,1200,Keyboard
P03,Monitor,,15000,Monitor
P04,Mouse,,NULL,Mouse
END

cat > order_items.csv <<'END'
order_id,product_id,quantity
1001,P01,1
1001,P02,2
1002,P02,1
1001,P01,3
1003,P01,1
END

cat > archive/2026-10/orders_old.csv <<'END'
order_id,customer_id,amount
901,C001,1200
902,C002,
903,C003,800
END

: > empty.csv
echo "not a csv" > notes.txt

echo "data ready: $(find . -type f | wc -l | tr -d ' ') files"
