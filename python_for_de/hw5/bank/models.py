from __future__ import annotations

import uuid
from abc import ABC, abstractmethod
from dataclasses import dataclass
from datetime import datetime

import pandas as pd

from bank.enums import AccountType, OperationStatus, OperationType
from bank.history import HistoryEntry
from bank.validation import validate_non_negative, validate_owner_name, validate_positive

ACCOUNT_NUMBER_PREFIX = "ACC-"
STARTING_ACCOUNT_NUMBER = 1000  # начальный старт для счетчика номеров


class BankAccount(ABC):
    _next_account_number: int = STARTING_ACCOUNT_NUMBER

    def __init__(
        self, owner: str, initial_balance: float = 0.0
    ) -> None:  # по умолчанию нач баланс равен нулю
        validate_owner_name(owner)
        validate_non_negative(
            initial_balance, "начальный баланс"
        )  # обрабатывает отриц значение баланса как ошибку
        self.owner = owner
        self.account_number = self._generate_account_number()
        self._balance = float(initial_balance)
        self._history: list[HistoryEntry] = []

    @classmethod
    def _generate_account_number(cls) -> str:
        number = BankAccount._next_account_number  # гарантируем уникальность номеров среди всех типов счетов
        BankAccount._next_account_number += 1
        return f"{ACCOUNT_NUMBER_PREFIX}{number}"

    @property
    @abstractmethod
    # узнать тип счета
    def account_type(self) -> AccountType: ...

    # узнать баланс
    def get_balance(self) -> float:
        return self._balance

    # получить историю счета
    def get_history(self) -> list[HistoryEntry]:
        return list(self._history)  # отдаем только копию списка

    # история операций в дф формате для графика
    def history_dataframe(self) -> pd.DataFrame:
        columns = ["operation_type", "amount", "timestamp", "balance_after", "status", "note"]
        if not self._history:
            return pd.DataFrame(columns=columns)
        return pd.DataFrame(
            [
                {
                    "operation_type": entry.operation_type.value,
                    "amount": entry.amount,
                    "timestamp": entry.timestamp,
                    "balance_after": entry.balance_after,
                    "status": entry.status.value,
                    "note": entry.note,
                }
                for entry in self._history
            ]
        )

    # аналитика посл крупных успешных операций
    def large_operations(self, n: int, threshold: float) -> list[HistoryEntry]:
        matches = [
            entry
            for entry in self._history
            if entry.status is OperationStatus.SUCCESS and entry.amount >= threshold
        ]
        matches.sort(key=lambda entry: entry.timestamp, reverse=True)
        return matches[:n]

    # операция пополнения (timestamp - опционально, по умолчанию текущее время)
    def deposit(self, amount: float, *, timestamp: datetime | None = None) -> HistoryEntry:
        return self._execute(OperationType.DEPOSIT, amount, timestamp=timestamp)

    # операция снятия (timestamp — опционально, по умолчанию текущее время)
    def withdraw(self, amount: float, *, timestamp: datetime | None = None) -> HistoryEntry:
        return self._execute(OperationType.WITHDRAW, amount, timestamp=timestamp)

    # перевод денег между счетами
    def transfer(self, to: BankAccount, amount: float) -> TransferResult:
        transfer_id = str(uuid.uuid4())  # гарантия различимости перевода
        outgoing = self._execute(
            OperationType.WITHDRAW,
            amount,
            transfer_id=transfer_id,
            counterparty=to.account_number,
        )
        if (
            outgoing.status is OperationStatus.FAIL
        ):  # если ошибка при списании у отправителя, то получателя не трогаем
            return TransferResult(transfer_id=transfer_id, outgoing=outgoing, incoming=None)

        incoming = to._execute(
            OperationType.DEPOSIT,
            amount,
            transfer_id=transfer_id,
            counterparty=self.account_number,
        )
        return TransferResult(transfer_id=transfer_id, outgoing=outgoing, incoming=incoming)

    def _check_withdrawal_limit(self, amount: float) -> str | None:
        if amount > self._balance:
            return "недостаточно средств на счёте"
        return None

    def _execute(
        self,
        operation_type: OperationType,
        amount: float,
        *,
        timestamp: datetime | None = None,
        transfer_id: str | None = None,
        counterparty: str | None = None,
    ) -> HistoryEntry:
        validate_positive(amount, "сумма операции")  # если <= 0, то выкидывает в ошибку
        timestamp = timestamp or datetime.now()

        note = self._check_withdrawal_limit(amount) if operation_type is OperationType.WITHDRAW else None

        if note is not None:  # когда на счете недостаточно средств
            entry = HistoryEntry(
                operation_type=operation_type,
                amount=amount,
                timestamp=timestamp,
                balance_after=self._balance,
                status=OperationStatus.FAIL,
                note=note,
                transfer_id=transfer_id,
                counterparty=counterparty,
            )
        else:
            delta = -amount if operation_type is OperationType.WITHDRAW else amount
            self._balance += delta
            entry = HistoryEntry(
                operation_type=operation_type,
                amount=amount,
                timestamp=timestamp,
                balance_after=self._balance,
                status=OperationStatus.SUCCESS,
                transfer_id=transfer_id,
                counterparty=counterparty,
            )

        self._history.append(entry)
        return entry


# расчетный счет
class CheckingAccount(BankAccount):  # ничего не переопределяем, наследуем от класса банковского счета
    @property
    def account_type(self) -> AccountType:
        return AccountType.CHECKING


# сберегательный счет
class SavingsAccount(BankAccount):
    _MAX_WITHDRAWAL_SHARE = 0.5  # лимит на снятие

    @property
    def account_type(self) -> AccountType:
        return AccountType.SAVINGS

    # начисление процентов на тек остаток
    def accrue_interest(self, rate: float, *, timestamp: datetime | None = None) -> HistoryEntry:
        validate_positive(rate, "процентная ставка")
        interest_amount = self._balance * rate  # сумма процентов считается от текущего баланса
        return self._execute(OperationType.INTEREST, interest_amount, timestamp=timestamp)

    # проерка лимита 50%
    def _check_withdrawal_limit(self, amount: float) -> str | None:
        base_violation = super()._check_withdrawal_limit(amount)  # если на счету недостаточно средств
        if base_violation is not None:
            return base_violation
        if amount > self._balance * self._MAX_WITHDRAWAL_SHARE:
            return "сумма снятия превышает 50% текущего баланса сберегательного счета"
        return None


# для удобства получения результата перевода между счетами
@dataclass(frozen=True)
class TransferResult:
    transfer_id: str
    outgoing: HistoryEntry
    incoming: HistoryEntry | None

    @property
    def succeeded(self) -> bool:
        return self.incoming is not None
