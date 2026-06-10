import time
from typing import List

Matrix = List[List[int]]


def task_1(exp: int):
    return exp**exp


def task_2(*args, **kwags):
    for value in args:
        print(value)

    for value in kwags.values():
        print(value)


def helper(func):
    def wrapper(*args, **kwargs):
        print("Hi, friend! What's your name?")
        func(*args, **kwargs)
        print("See you soon!")
    return wrapper


@helper
def task_3(name: str):
    print(f"Hello! My name is {name}.")


def timer(func):
    def wrapper(*args, **kwargs):
        start_time = time.perf_counter()

        result = func(*args, **kwargs)

        end_time = time.perf_counter()
        run_time = end_time - start_time

        print(f"Finished {func.__name__} in {run_time:.4f} secs")
        return result

    return wrapper


@timer
def task_4():
    return len([1 for _ in range(0, 10**8)])


def task_5(matrix: Matrix) -> Matrix:
    result = []

    for col in range(len(matrix[0])):
        row = []

        for r in range(len(matrix)):
            row.append(matrix[r][col])

        result.append(row)

    return result


def task_6(queue: str):
    balance = 0
    for ch in queue:
        if ch == "(":
            balance += 1
        elif ch == ")":
            balance -= 1
        if balance < 0:
            return False
    return balance == 0
