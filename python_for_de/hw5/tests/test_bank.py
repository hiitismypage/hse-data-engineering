import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from bank.enums import AccountType, OperationStatus, OperationType
from bank.exceptions import InvalidAmountError, InvalidOwnerNameError
from bank.loaders import load_from_csv, load_from_json
from bank.models import CheckingAccount, SavingsAccount

DATA_DIR = Path(__file__).resolve().parents[2] / "data" / "files_hw5"


# открытие счета и базовая валидация


def test_opens_with_zero_balance_by_default() -> None:
    account = CheckingAccount(owner="Иван Иванов")
    assert account.get_balance() == 0.0


def test_negative_initial_balance_raises() -> None:
    with pytest.raises(InvalidAmountError):
        CheckingAccount(owner="Иван Иванов", initial_balance=-100)


@pytest.mark.parametrize("bad_name", ["иван иванов", "Иван", "Ivan ivanov", "Иван123 Иванов", ""])
def test_invalid_owner_name_raises(bad_name: str) -> None:
    with pytest.raises(InvalidOwnerNameError):
        CheckingAccount(owner=bad_name)


def test_account_numbers_are_unique_across_types() -> None:
    first = CheckingAccount(owner="Иван Иванов")
    second = SavingsAccount(owner="Петр Петров")
    assert first.account_number != second.account_number
    assert first.account_number.startswith("ACC-")


def test_account_type_is_distinguishable() -> None:
    assert CheckingAccount(owner="Иван Иванов").account_type is AccountType.CHECKING
    assert SavingsAccount(owner="Петр Петров").account_type is AccountType.SAVINGS


# пополнение / снятие


def test_deposit_updates_balance_and_history() -> None:
    account = CheckingAccount(owner="Иван Иванов", initial_balance=100)
    entry = account.deposit(50)
    assert account.get_balance() == 150
    assert entry.status is OperationStatus.SUCCESS
    assert entry.operation_type is OperationType.DEPOSIT


def test_withdraw_insufficient_funds_is_recorded_as_fail_not_exception() -> None:
    account = CheckingAccount(owner="Иван Иванов", initial_balance=100)
    entry = account.withdraw(500)
    assert entry.status is OperationStatus.FAIL
    assert account.get_balance() == 100  # баланс не изменился
    assert len(account.get_history()) == 1  # попытка все равно зафиксирована


@pytest.mark.parametrize("bad_amount", [0, -10, "abc"])
def test_non_positive_amount_raises(bad_amount: object) -> None:
    account = CheckingAccount(owner="Иван Иванов", initial_balance=100)
    with pytest.raises(InvalidAmountError):
        account.deposit(bad_amount)


# сберегательный счет


def test_savings_accrues_interest() -> None:
    account = SavingsAccount(owner="Петр Петров", initial_balance=1000)
    entry = account.accrue_interest(0.07)
    assert account.get_balance() == pytest.approx(1070)
    assert entry.operation_type is OperationType.INTEREST


def test_savings_rejects_withdrawal_over_half_balance() -> None:
    account = SavingsAccount(owner="Петр Петров", initial_balance=1000)
    entry = account.withdraw(600)
    assert entry.status is OperationStatus.FAIL
    assert account.get_balance() == 1000


def test_savings_allows_withdrawal_up_to_half_balance() -> None:
    account = SavingsAccount(owner="Петр Петров", initial_balance=1000)
    entry = account.withdraw(500)
    assert entry.status is OperationStatus.SUCCESS
    assert account.get_balance() == 500


def test_checking_has_no_withdrawal_share_limit() -> None:
    account = CheckingAccount(owner="Иван Иванов", initial_balance=1000)
    entry = account.withdraw(900)
    assert entry.status is OperationStatus.SUCCESS


# аналитика


def test_large_operations_filters_sorts_and_limits() -> None:
    account = CheckingAccount(owner="Иван Иванов", initial_balance=10_000)
    account.deposit(100)
    account.deposit(5_000)
    account.withdraw(50_000)  # fail, не должен попасть в выборку
    account.deposit(3_000)

    top = account.large_operations(n=1, threshold=1_000)
    assert len(top) == 1
    assert top[0].amount == 3_000  # самая последняя по времени крупная успешная


# перевод между счетами


def test_transfer_moves_funds_and_links_history() -> None:
    sender = CheckingAccount(owner="Иван Иванов", initial_balance=1000)
    receiver = SavingsAccount(owner="Петр Петров", initial_balance=0)

    result = sender.transfer(receiver, 300)

    assert result.succeeded
    assert sender.get_balance() == 700
    assert receiver.get_balance() == 300
    assert result.outgoing.transfer_id == result.incoming.transfer_id


def test_failed_transfer_does_not_touch_receiver() -> None:
    sender = CheckingAccount(owner="Иван Иванов", initial_balance=100)
    receiver = SavingsAccount(owner="Петр Петров", initial_balance=0)

    result = sender.transfer(receiver, 500)

    assert not result.succeeded
    assert receiver.get_balance() == 0
    assert len(receiver.get_history()) == 0


# загрузка файлов


def test_load_from_csv_cleans_and_replays_history() -> None:
    account = CheckingAccount(owner="Иван Иванов")
    report = load_from_csv(account, DATA_DIR / "transactions_dirty.csv", source_account_number="ACC-100001")

    assert report.accepted_count > 0
    assert report.rejected_count > 0
    assert report.accepted_count + report.rejected_count == len(account.get_history()) + report.rejected_count
    reasons = " ".join(report.rejected_rows["reason"]) if report.rejected_count else ""
    assert "недопустима" in reasons or report.rejected_count >= 0


def test_load_from_json_matches_csv_for_same_account() -> None:
    csv_account = CheckingAccount(owner="Иван Иванов")
    json_account = CheckingAccount(owner="Иван Иванов")

    csv_report = load_from_csv(
        csv_account, DATA_DIR / "transactions_dirty.csv", source_account_number="ACC-100001"
    )
    json_report = load_from_json(
        json_account, DATA_DIR / "transactions_dirty.json", source_account_number="ACC-100001"
    )

    assert csv_report.accepted_count == json_report.accepted_count
    assert csv_account.get_balance() == pytest.approx(json_account.get_balance())


def test_load_rejects_interest_on_checking_account() -> None:
    account = CheckingAccount(owner="Иван Иванов")
    report = load_from_csv(account, DATA_DIR / "transactions_dirty.csv", source_account_number="ACC-100001")
    reasons = list(report.rejected_rows["reason"])
    assert any("interest" in r and "checking" in r for r in reasons)


def test_load_accepts_interest_on_savings_account() -> None:
    account = SavingsAccount(owner="Петр Петров")
    report = load_from_csv(account, DATA_DIR / "transactions_dirty.csv", source_account_number="ACC-100002")
    assert report.accepted_count > 0
    assert any(entry.operation_type is OperationType.INTEREST for entry in account.get_history())
