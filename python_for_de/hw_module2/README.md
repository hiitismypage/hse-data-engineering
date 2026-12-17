# ДЗ модуля 2. Авиаперевозки США, февраль-март 2024

Решение в ноутбуке `hw_module2.ipynb`, выводы ячеек сохранены.

Период февраль-март 2024 (фамилия на Б). Результаты лежат под префиксом
`s3://de-hse-2026-11/k_v_balashova/`:

- `flights/` - реестр рейсов
- `weather/` - погодные наблюдения
- `flights_weather/` - рейсы с погодой, по этому набору строится отчет

## Запуск

Нужны Python 3.13 и JDK 17 или 21.

```bash
python3.13 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
jupyter lab
```

Параметры S3 ноутбук читает из файла `.env` в этой папке или уровнем выше:

```
S3_ENDPOINT=
S3_REGION=
AWS_ACCESS_KEY_ID=
AWS_SECRET_ACCESS_KEY=
```

Ноутбук выполняется сверху вниз примерно за 10 минут.
