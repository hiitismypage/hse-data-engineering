from enum import Enum


class OperationType(str, Enum):
    DEPOSIT = "deposit"
    WITHDRAW = "withdraw"
    INTEREST = "interest"


class OperationStatus(str, Enum):
    SUCCESS = "success"
    FAIL = "fail"


class AccountType(str, Enum):
    CHECKING = "checking"
    SAVINGS = "savings"
