#!/usr/bin/env python3
"""Regenerate each PECF in a directory and compare its ECF by element hierarchy, counts and attributes only."""

import argparse
import re
from collections import Counter
from contextlib import nullcontext
from pathlib import Path
import subprocess
import tempfile
from xml.dom import minidom
from xml.parsers.expat import ExpatError


def normalize_location(value):
    path = value.replace("\\", "/")
    trimmed = path.rstrip("/")
    if path and not trimmed:
        return "/"
    if trimmed != path and re.fullmatch("[A-Za-z]:", trimmed):
        return trimmed + "/"
    return trimmed


def normalize_attribute(name, value):
    if name in ("name", "library_target", "uuid"):
        return value.casefold()
    if name == "location":
        return normalize_location(value)
    return value


def element_key(node):
    """Sort attributes and child subtrees while retaining every occurrence."""
    attributes = tuple(sorted(
        (name, normalize_attribute(name, value))
        for name, value in node.attributes.items()
    ))
    children = tuple(sorted(
        element_key(child) for child in node.childNodes
        if child.nodeType == child.ELEMENT_NODE
    ))
    return node.tagName, attributes, children


def compare_elements(old, new, parent=""):
    tag, attrs, children = old
    if tag != new[0]:
        return f"{parent or '/'}: expected <{tag}>, got <{new[0]}>"
    path = f"{parent}/{tag}"
    left, right = dict(attrs), dict(new[1])
    for name in sorted(left.keys() | right.keys()):
        if left.get(name) != right.get(name):
            return f"{path}/@{name}: expected {left.get(name)!r}, got {right.get(name)!r}"

    if children == new[2]:
        return None
    if "name" in left:
        path += f"[@name={left['name']!r}]"
    expected, actual = Counter(children), Counter(new[2])
    missing, extra = expected - actual, actual - expected
    if missing and extra:
        return compare_elements(next(iter(missing)), next(iter(extra)), path)
    child = next(iter(missing or extra))
    return (f"{path}: expected {expected[child]} copies of <{child[0]}> "
            f"with attributes {dict(child[1])!r} and matching children, got {actual[child]}")


def difference(old, new):
    return compare_elements(element_key(old.documentElement), element_key(new.documentElement))


def parse(path):
    try:
        return minidom.parse(str(path))
    except ExpatError as exc:
        raise ValueError(f"{path}: {exc}") from exc


def check(source, keep=False):
    existing = source.with_suffix(".ecf")
    with parse(existing) as old, (
        nullcontext(tempfile.mkdtemp(prefix="check_pecf-")) if keep else tempfile.TemporaryDirectory()
    ) as folder:
        output = Path(folder) / existing.name
        result = subprocess.run(
            ["el_eiffel", "-pecf_to_xml", "-in", str(source), "-out", str(output)],
            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors="replace",
            stdin=subprocess.DEVNULL,
        )
        if keep and output.is_file():
            print(f"Generated file: {output}")
        if result.returncode or not output.is_file():
            return f"conversion failed (exit {result.returncode})\n{result.stdout.strip()}"
        with parse(output) as new:
            return difference(old, new)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    parser.add_argument("--ignore-comments", action="store_true",
                        help=argparse.SUPPRESS)
    parser.add_argument("--keep", action="store_true",
                        help="keep generated ECF files in temporary directories and print their paths")
    args = parser.parse_args()
    directory = args.directory.resolve()
    if not directory.is_dir():
        parser.error(f"not a directory: {directory}")
    sources = sorted(p for p in directory.glob("*.pecf") if p.is_file())
    if not sources:
        parser.error(f"no .pecf files in {directory}")
    for checked, source in enumerate(sources, 1):
        try:
            error = check(source, args.keep)
        except (OSError, ValueError) as exc:
            error = str(exc)
        if error:
            print(f"FAIL {source.name}: {error}")
            print(f"{checked} checked, 1 failed")
            return 1
        print(f"PASS {source.name}")
    print(f"{len(sources)} checked, 0 failed")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
