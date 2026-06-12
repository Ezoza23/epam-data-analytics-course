from collections import Counter
import os
from pathlib import Path
from random import choice
from random import seed
from typing import List, Union
import string
import requests
from requests.exceptions import RequestException
# from gensim.utils import simple_preprocess


S5_PATH = Path(os.path.realpath(__file__)).parent

PATH_TO_NAMES = S5_PATH / "names.txt"
PATH_TO_SURNAMES = S5_PATH / "last_names.txt"
PATH_TO_OUTPUT = S5_PATH / "sorted_names_and_surnames.txt"
PATH_TO_TEXT = S5_PATH / "random_text.txt"
PATH_TO_STOP_WORDS = S5_PATH / "stop_words.txt"


def task_1():
    seed(1)
    with open("names.txt", "r") as names_file:
        names = [name.strip().lower() for name in names_file]

    with open("last_names.txt", "r") as last_names_file:
        surnames = [surname.strip() for surname in last_names_file]

    names.sort()

    with open("sorted_names_and_surnames.txt", "w") as output_file:
        for name in names:
            output_file.write(f"{name} {choice(surnames)}\n")


def task_2(top_k: int):
    with open("stop_words.txt") as f:
        stop_words = set(word.strip().lower() for word in f)

    with open("random_text.txt") as f:
        text = f.read().lower()

    for ch in string.punctuation:
        text = text.replace(ch, " ")

    words = [word for word in text.split() if word not in stop_words]

    return Counter(words).most_common(top_k)


def task_3(url: str):
    response = requests.get(
        url,
        headers={
            "User-Agent": (
                "Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
                "AppleWebKit/537.36 (KHTML, like Gecko) "
                "Chrome/137.0.0.0 Safari/537.36"
            )
        },
        allow_redirects=True,
    )

    try:
        response.raise_for_status()
    except RequestException:
        raise RequestException()

    return response


def task_4(data: List[Union[int, str, float]]):
    try:
        return sum(data)
    except TypeError:
        return sum(float(item) for item in data)


def task_5():
    try:
        a, b = input().split()
        print(float(a) / float(b))
    except ZeroDivisionError:
        print("Can't divide by zero")
    except ValueError:
        print("Entered value is wrong")
