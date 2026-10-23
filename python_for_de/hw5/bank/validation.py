import re

from bank.exceptions import InvalidAmountError, InvalidOwnerNameError

# ограничения на имя владельца
_OWNER_NAME_PATTERN = re.compile(r"^([A-Z][a-z]+|[А-ЯЁ][а-яё]+) ([A-Z][a-z]+|[А-ЯЁ][а-яё]+)$")


# проверка, что значение строго больше нуля
def validate_positive(value: float, field_name: str) -> None:
    if not isinstance(value, (int, float)) or isinstance(value, bool) or value <= 0:
        raise InvalidAmountError(f"{field_name} должна быть положительным числом, получено: {value!r}")


# проверка, что нач баланс не меньше нуля
def validate_non_negative(value: float, field_name: str) -> None:
    if not isinstance(value, (int, float)) or isinstance(value, bool) or value < 0:
        raise InvalidAmountError(f"{field_name} не может быть отрицательным, получено: {value!r}")


# валидация имени владельца
def validate_owner_name(name: str) -> None:
    if not isinstance(name, str) or not _OWNER_NAME_PATTERN.match(name.strip()):
        raise InvalidOwnerNameError(
            f"Имя владельца должно быть в формате «Имя Фамилия» (кириллица или латиница), получено: {name!r}"
        )
