#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
rm -rf data
mkdir -p data/logs/app data/logs/nginx
cd data

cat > employees.txt <<'END'
ivan IT 120000
anna HR 85000
petr IT 98000
maria Sales 110000
oleg IT 150000
nina Sales 72000
sergey HR 91000
END
tr ' ' ',' < employees.txt > employees.csv

cat > users.txt <<'END'
ivan
anna
petr
anna
maria
oleg
ivan
nina
maria
END

cat > app.log <<'END'
2026-11-11 09:00:01 INFO  Application started
2026-11-11 09:00:02 DEBUG Loading config
2026-11-11 09:01:10 WARN  Slow query: 1200 ms
2026-11-11 09:01:15 ERROR DatabaseError: connection reset
2026-11-11 09:03:05 ERROR TimeoutError: payment service did not respond
2026-11-11 09:04:12 WARN  Disk usage 85%
2026-11-11 09:05:01 ERROR DatabaseError: deadlock detected
2026-11-11 09:10:00 INFO  Application stopped
END

cat > access.log <<'END'
192.168.1.10 - - [11/Nov/2026:09:00:01] "GET /index.html" 200
192.168.1.11 - - [11/Nov/2026:09:00:05] "GET /api/orders" 200
10.0.0.5 - - [11/Nov/2026:09:00:09] "POST /api/pay" 500
192.168.1.10 - - [11/Nov/2026:09:00:12] "GET /api/orders" 200
172.16.0.3 - - [11/Nov/2026:09:00:20] "GET /admin" 403
10.0.0.5 - - [11/Nov/2026:09:00:25] "POST /api/pay" 500
192.168.1.12 - - [11/Nov/2026:09:00:31] "GET /index.html" 200
192.168.1.10 - - [11/Nov/2026:09:00:40] "GET /api/users" 200
10.0.0.7 - - [11/Nov/2026:09:00:44] "GET /api/report" 504
192.168.1.11 - - [11/Nov/2026:09:00:50] "GET /api/orders" 200
10.0.0.5 - - [11/Nov/2026:09:01:02] "POST /api/pay" 500
192.168.1.13 - - [11/Nov/2026:09:01:15] "GET /index.html" 200
192.168.1.10 - - [11/Nov/2026:09:01:20] "GET /api/orders" 200
END

cp app.log logs/app/app.log
printf '2026-11-11 ERROR worker failed\n' > logs/app/worker.log
cp access.log "logs/nginx/access 2026-11-11.log"

echo "data ready: $(find . -type f | wc -l | tr -d ' ') files"
