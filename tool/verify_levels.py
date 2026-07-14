#!/usr/bin/env python3
"""Verify every Trace level has a Hamiltonian path from its start cell."""

from __future__ import annotations

import re
import sys
from collections import defaultdict
from pathlib import Path

DIRS = ((0, 1), (0, -1), (1, 0), (-1, 0))


def parse_levels(path: Path) -> list[dict]:
    text = path.read_text()
    levels = []
    pattern = re.compile(
        r"Level\(\s*id:\s*(\d+),\s*rows:\s*(\d+),\s*cols:\s*(\d+),"
        r"\s*start:\s*GridPos\((\d+),\s*(\d+)\)(?:,\s*blocked:\s*\[(.*?)\])?",
        re.S,
    )
    for match in pattern.finditer(text):
        blocked = []
        if match.group(6):
            for cell in re.finditer(
                r"GridPos\((\d+),\s*(\d+)\)", match.group(6)
            ):
                blocked.append((int(cell.group(1)), int(cell.group(2))))
        levels.append(
            {
                "id": int(match.group(1)),
                "rows": int(match.group(2)),
                "cols": int(match.group(3)),
                "start": (int(match.group(4)), int(match.group(5))),
                "blocked": blocked,
            }
        )
    return levels


def is_solvable(rows: int, cols: int, blocked: list[tuple[int, int]], start, limit=5_000_000) -> bool:
    blocked_set = set(blocked)
    start = tuple(start)
    if start in blocked_set:
        return False

    target = rows * cols - len(blocked_set)

    def dfs(path: list[tuple[int, int]], visited: set[tuple[int, int]]) -> bool:
        nonlocal limit
        limit -= 1
        if limit <= 0:
            return False
        if len(path) == target:
            return True

        row, col = path[-1]
        neighbors = []
        for d_row, d_col in DIRS:
            next_row, next_col = row + d_row, col + d_col
            if (
                0 <= next_row < rows
                and 0 <= next_col < cols
                and (next_row, next_col) not in blocked_set
                and (next_row, next_col) not in visited
            ):
                degree = 0
                for d_row2, d_col2 in DIRS:
                    alt_row, alt_col = next_row + d_row2, next_col + d_col2
                    if (
                        0 <= alt_row < rows
                        and 0 <= alt_col < cols
                        and (alt_row, alt_col) not in blocked_set
                        and (alt_row, alt_col) not in visited
                        and (alt_row, alt_col) != (next_row, next_col)
                    ):
                        degree += 1
                neighbors.append((degree, (next_row, next_col)))

        neighbors.sort()
        for _, nxt in neighbors:
            path.append(nxt)
            visited.add(nxt)
            if dfs(path, visited):
                return True
            visited.remove(nxt)
            path.pop()
        return False

    return dfs([start], {start})


def main() -> int:
    levels_path = Path(__file__).resolve().parents[1] / "lib/data/levels.dart"
    levels = parse_levels(levels_path)
    if len(levels) != 40:
        print(f"Expected 40 levels, found {len(levels)}")
        return 1

    unsolvable = []
    signatures: dict[tuple, list[int]] = defaultdict(list)

    for level in levels:
        ok = is_solvable(level["rows"], level["cols"], level["blocked"], level["start"])
        signature = (level["rows"], level["cols"], tuple(sorted(level["blocked"])))
        signatures[signature].append(level["id"])
        status = "OK" if ok else "UNSOLVABLE"
        print(
            f"Level {level['id']:02d}: {level['rows']}x{level['cols']} "
            f"start={level['start']} blocks={len(level['blocked'])} {status}"
        )
        if not ok:
            unsolvable.append(level["id"])

    duplicates = {sig: ids for sig, ids in signatures.items() if len(ids) > 1}
    if duplicates:
        print("\nDuplicate boards:")
        for sig, ids in sorted(duplicates.items(), key=lambda item: item[1][0]):
            print(f"  {sig[0]}x{sig[1]} blocks={len(sig[2])}: {ids}")

    if unsolvable:
        print(f"\nUnsolvable levels: {unsolvable}")
        return 1

    print("\nAll levels solvable.")
    return 0


if __name__ == "__main__":
    sys.exit(main())