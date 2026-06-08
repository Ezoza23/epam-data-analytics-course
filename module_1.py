from typing import List


def task_1(array: List[int], target: int) -> List[int]:
    seen = set()
    for num in array:
        needed = target - num
        if needed in seen:
            return [needed, num]
        seen.add(num)
    return []


def task_2(number: int) -> int:
    sign = -1 if number < 0 else 1
    number = abs(number)
    reversed_num = 0
    while number != 0:
        digit = number % 10
        reversed_num = reversed_num * 10 + digit
        number //= 10
    return sign * reversed_num


def task_3(array: List[int]) -> int:
    seen = set()
    for num in array:
        if num in seen:
            return num
        seen.add(num)
    return -1


def task_4(string: str) -> int:
    roman_map = {
    "I": 1,
    "V": 5,
    "X": 10,
    "L": 50,
    "C": 100,
    "D": 500,
    "M": 1000}
    output = 0
    i = 0
    while i < len(string):
        if i + 1 < len(string) and roman_map[string[i]] < roman_map[string[i + 1]]:
            output += roman_map[string[i + 1]] - roman_map[string[i]]
            i += 2
        else:
            output += roman_map[string[i]]
            i += 1
    return output


def task_5(array: List[int]) -> int:
    if not array:
        return None
    minimum_value=array[0]
    for i in array:
        if i<minimum_value:
            minimum_value=i
    return minimum_value
