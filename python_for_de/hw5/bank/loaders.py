from __future__ import annotations

import csv
import json
from datetime import datetime
from pathlib import Path
from typing import Any

import pandas as pd

from bank.enums import AccountType, OperationType
from bank.history import CleaningReport
from bank.models import BankAccount

_DATE_FORMATS = ("%Y-%m-%d %H:%M:%S", "%d/%m/%Y %H:%M")

# разрешенные операции в зависимости от типа счета
_ALLOWED_OPERATIONS_BY_ACCOUNT_TYPE: dict[AccountType, frozenset[str]] = {
    AccountType.CHECKING: frozenset({OperationType.DEPOSIT.value, OperationType.WITHDRAW.value}),
    AccountType.SAVINGS: frozenset(
        {OperationType.DEPOSIT.value, OperationType.WITHDRAW.value, OperationType.INTEREST.value}
    ),
}
_VALID_STATUS_TOKENS = frozenset({"success", "fail"})


def _parse_amount(raw: Any) -> float | None:
    try:
        amount = float(raw)
    except (TypeError, ValueError):
        return None
    return amount if amount > 0 else None


def _parse_timestamp(raw: Any) -> datetime | None:
    if not isinstance(raw, str) or not raw.strip():
        return None
    for fmt in _DATE_FORMATS:
        try:
            return datetime.strptime(raw.strip(), fmt)
        except ValueError:
            continue
    return None


# проверка входящей строки на валидность (опечатки, пустые/отриц суммы, некорректные даты или статусы)
def _validate_row(row: dict[str, Any], account: BankAccount) -> tuple[OperationType, float, datetime] | str:
    operation_token = str(row.get("operation", "")).strip()
    if operation_token not in {op.value for op in OperationType}:
        return f"неизвестный тип операции: {operation_token!r}"

    allowed = _ALLOWED_OPERATIONS_BY_ACCOUNT_TYPE[account.account_type]
    if operation_token not in allowed:
        return f"операция {operation_token!r} недопустима для счёта типа {account.account_type.value}"

    amount = _parse_amount(row.get("amount"))
    if amount is None:
        return "сумма пустая, отрицательная или нечисловая"

    timestamp = _parse_timestamp(row.get("date"))
    if timestamp is None:
        return "дата не распознана или некорректна"

    status_token = str(row.get("status", "")).strip()
    if status_token not in _VALID_STATUS_TOKENS:
        return f"некорректный статус: {status_token!r}"

    return OperationType(operation_token), amount, timestamp


def _load_history(
    account: BankAccount, rows: list[dict[str, Any]], source_account_number: str
) -> CleaningReport:
    own_rows = [row for row in rows if str(row.get("account_number", "")).strip() == source_account_number]

    accepted: list[tuple[OperationType, float, datetime]] = []
    rejected: list[dict[str, Any]] = []

    for row in own_rows:
        result = _validate_row(row, account)
        if isinstance(result, str):
            rejected.append({**row, "reason": result})
        else:
            accepted.append(result)

    # Применяем принятые операции в хронологическом порядке — баланс должен
    # соответствовать именно последовательности принятых операций.
    accepted.sort(key=lambda item: item[2])
    for operation_type, amount, timestamp in accepted:
        account._execute(operation_type, amount, timestamp=timestamp)

    return CleaningReport(
        accepted_count=len(accepted),
        rejected_count=len(rejected),
        rejected_rows=pd.DataFrame(rejected),
    )


def load_from_csv(account: BankAccount, path: Path, *, source_account_number: str) -> CleaningReport:
    with Path(path).open(newline="", encoding="utf-8") as f:
        rows = list(csv.DictReader(f))
    return _load_history(account, rows, source_account_number)


def load_from_json(account: BankAccount, path: Path, *, source_account_number: str) -> CleaningReport:
    with Path(path).open(encoding="utf-8") as f:
        rows = json.load(f)
    return _load_history(account, rows, source_account_number)
