# from collections import defaultdict as dd
from itertools import product
from typing import Any, Dict, List, Tuple


def task_1(data_1: Dict[str, int], data_2: Dict[str, int]):
    result = data_1.copy()
    for key, value in data_2.items():
        if key in result:
            result[key] += value
        else:
            result[key] = value
    return result


def task_2():
    dictionary={}
    for i in range(1, 16):
        dictionary[i]=i*i
    return dictionary


def task_3(data: Dict[Any, List[str]]):
    values = data.values()
    return [''.join(comb) for comb in product(*values)]



def task_4(data: Dict[str, int]):
    d=data.copy()
    k=sorted(d, key=d.get, reverse=True)[:3]
    return k


def task_5(data: List[Tuple[Any, Any]]) -> Dict[str, List[int]]:
    result={}
    for i in data:
        if i[0] in result:
            result[i[0]].append(i[1])
        else:
            result[i[0]]=[i[1]]
    return result


def task_6(data: List[Any]):
    result = []
    for item in data:
        if item not in result:
            result.append(item)
    return result


def task_7(words: [List[str]]) -> str:
    if not words:
        return ""
    prefix = words[0]
    for word in words[1:]:
        while not word.startswith(prefix):
            prefix = prefix[:-1]
            if not prefix:
                return ""
    return prefix


def task_8(haystack, needle):
    if needle == "":
        return 0
    if haystack == "":
        return -1

    n = len(needle)

    for i in range(len(haystack) - n + 1):
        if haystack[i:i+n] == needle:
            return i

    return -1
