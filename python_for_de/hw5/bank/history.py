from __future__ import annotations

from dataclasses import dataclass, field
from datetime import datetime

import pandas as pd

from bank.enums import OperationStatus, OperationType


@dataclass(frozen=True)
class HistoryEntry:  # запись истории операции по счету
    operation_type: OperationType
    amount: float
    timestamp: datetime
    balance_after: float
    status: OperationStatus
    note: str | None = None
    transfer_id: str | None = None
    counterparty: str | None = None

    # отдает в читаемом виде историю операций по счету
    def __str__(self) -> str:
        base = (
            f"[{self.timestamp:%Y-%m-%d %H:%M:%S}] {self.operation_type.value:<8} "
            f"{self.amount:>10.2f} -> баланс {self.balance_after:>10.2f} ({self.status.value})"
        )
        if self.transfer_id:
            base += f" [transfer {self.transfer_id[:8]} <-> {self.counterparty}]"
        return f"{base} — {self.note}" if self.note else base


# отчет об отбраковке
@dataclass
class CleaningReport:
    accepted_count: int
    rejected_count: int
    rejected_rows: pd.DataFrame = field(default_factory=pd.DataFrame)

    # сумма принятых и отклоненных записей
    @property
    def total_count(self) -> int:
        return self.accepted_count + self.rejected_count

    # группировка по причинам
    def reasons_breakdown(self) -> pd.Series:
        if self.rejected_rows.empty or "reason" not in self.rejected_rows.columns:
            return pd.Series(dtype=int)
        return self.rejected_rows["reason"].value_counts()

    # сборка итогого отчета
    def summary(self) -> str:
        lines = [
            f"Принято строк: {self.accepted_count}",
            f"Отклонено строк: {self.rejected_count} из {self.total_count}",
        ]
        breakdown = self.reasons_breakdown()
        if not breakdown.empty:
            lines.append("Причины отклонения:")
            lines.extend(f"  - {reason}: {count}" for reason, count in breakdown.items())
        return "\n".join(lines)
