import sys
from . import add

def main():
    args = sys.argv[1:]
    if len(args) == 3 and args[0] == "add":
        a, b = int(args[1]), int(args[2])
        print(add(a, b))
    else:
        print("Usage: python -m mycalc add <a> <b>")
