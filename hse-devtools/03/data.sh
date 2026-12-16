#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"
rm -rf data
mkdir -p data/logs/app data/logs/nginx data/logs/old data/tmp data/export
cd data

cat > app.log <<'EOF'
2026-10-06 09:00:01 INFO  Application started
2026-10-06 09:00:02 DEBUG Loading config from config.conf
2026-10-06 09:00:03 INFO  Connected to database
2026-10-06 09:01:10 WARN  Slow query: 1200 ms
2026-10-06 09:01:15 ERROR DatabaseError: connection reset
2026-10-06 09:02:00 DEBUG Cache warmed up
2026-10-06 09:02:30 INFO  User ivan logged in
2026-10-06 09:03:05 ERROR TimeoutError: payment service did not respond
2026-10-06 09:03:06 INFO  Retry payment request
2026-10-06 09:03:40 Error ValidationError: empty email
2026-10-06 09:04:00 DEBUG Request id=42 finished
2026-10-06 09:04:12 WARN  Disk usage 85%
2026-10-06 09:05:01 ERROR DatabaseError: deadlock detected
2026-10-06 09:05:30 INFO  error_code=0 health check ok
2026-10-06 09:06:00 INFO  3 errors fixed by retry
2026-10-06 09:06:45 error TimeoutError: cache did not respond
2026-10-06 09:07:10 DEBUG GC pause 15 ms
2026-10-06 09:07:20 ERROR DatabaseError: connection reset
2026-10-06 09:08:00 INFO  User anna logged in
2026-10-06 09:08:30 WARN  Retry limit reached
2026-10-06 09:09:00 ERROR ValidationError: wrong amount
2026-10-06 09:10:00 INFO  Application stopped
EOF

cat > error.log <<'EOF'
2026-10-06 09:01:15 ERROR DatabaseError: connection reset
2026-10-06 09:03:05 ERROR TimeoutError: payment service did not respond
2026-10-06 09:05:01 ERROR DatabaseError: deadlock detected
EOF

cat > access.log <<'EOF'
192.168.1.10 - - [06/Oct/2026:09:00:01] "GET /index.html" 200 INFO
192.168.1.11 - - [06/Oct/2026:09:00:05] "GET /api/orders" 200 INFO
10.0.0.5 - - [06/Oct/2026:09:00:09] "POST /api/pay" 500 ERROR
192.168.1.10 - - [06/Oct/2026:09:00:12] "GET /api/orders" 200 INFO
172.16.0.3 - - [06/Oct/2026:09:00:20] "GET /admin" 403 ERROR
10.0.0.5 - - [06/Oct/2026:09:00:25] "POST /api/pay" 500 ERROR
192.168.1.12 - - [06/Oct/2026:09:00:31] "GET /index.html" 200 INFO
192.168.1.10 - - [06/Oct/2026:09:00:40] "GET /api/users" 200 INFO
10.0.0.7 - - [06/Oct/2026:09:00:44] "GET /api/report" 504 ERROR
192.168.1.11 - - [06/Oct/2026:09:00:50] "GET /api/orders" 200 INFO
10.0.0.5 - - [06/Oct/2026:09:01:02] "POST /api/pay" 500 ERROR
172.16.0.3 - - [06/Oct/2026:09:01:10] "GET /admin" 403 ERROR
192.168.1.13 - - [06/Oct/2026:09:01:15] "GET /index.html" 200 INFO
192.168.1.10 - - [06/Oct/2026:09:01:20] "GET /api/orders" 200 INFO
10.0.0.8 - - [06/Oct/2026:09:01:33] "POST /api/login" 401 ERROR
192.168.1.11 - - [06/Oct/2026:09:01:40] "GET /index.html" 200 INFO
10.0.0.7 - - [06/Oct/2026:09:01:52] "GET /api/report" 504 ERROR
192.168.1.14 - - [06/Oct/2026:09:02:01] "GET /api/users" 200 INFO
EOF

cat > users.txt <<'EOF'
ivan
ivan
anna
petr
anna
maria
oleg
oleg
oleg
Ivan
IVAN
anna
sergey
petr
ivan
nina
maria
anna
EOF

printf '%s\n' 15 3 100 42 7 256 9 64 > numbers.txt
printf '%s\n' 10K 25M 2G 500K 1M 300K > files.txt

cat > employees.txt <<'EOF'
ivan IT 120000
anna HR 85000
petr IT 98000
maria Sales 110000
oleg IT 150000
nina Sales 72000
sergey HR 91000
EOF
tr ' ' ',' < employees.txt > employees.csv

cat > article.txt <<'EOF'
Linux is a family of open source operating systems.
Most servers in data centers run Linux.
The shell lets you combine small tools into pipelines.
EOF

printf 'Привет, мир\nhello\n' > text.txt

cat > data.txt <<'EOF'
# список серверов
web01   10.0.0.1

    db01    10.0.0.2
# резерв
	backup01 10.0.0.3

cache01 10.0.0.4
EOF

cat > config.txt <<'EOF'
db_host=localhost db_replica=localhost
api_url=http://localhost:8080/api
log_level=ERROR alert_level=ERROR
EOF

cat > config.conf <<'EOF'
# настройки web-app
APP_NAME=web-app

# сеть
HOST=0.0.0.0
PORT=8080
  # отладка
DEBUG=false

LOG_LEVEL=INFO
EOF

cp app.log logs/app/app.log
cp error.log logs/app/error.log
printf '2026-10-06 DEBUG start\n2026-10-06 ERROR debug ERROR line\n' > logs/app/debug.log
cp access.log logs/nginx/access.log
printf '2026-01-10 ERROR archived ERROR\n' > logs/old/archive.LOG
printf '2026-10-06 WARN service\n' > logs/old/service.Log
mkfile -n 12m logs/app/big.log
mkfile -n 6m logs/nginx/requests.log
mkfile -n 11m export/dump.bin
printf 'id,amount\n1,100\n' > export/report.csv
printf '{"id": 1}\n' > export/report.json
touch tmp/session1.tmp tmp/session2.tmp tmp/today.tmp
touch -t 202608010000 tmp/session1.tmp tmp/session2.tmp
touch -t 202605010000 logs/old/archive.LOG logs/old/service.Log logs/nginx/requests.log

echo "data ready: $(find . -type f | wc -l | tr -d ' ') files"
