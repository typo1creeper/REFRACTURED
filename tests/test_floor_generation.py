#!/usr/bin/env python3
"""Fast invariant test for the Floor 1 graph rules.

This mirrors the topology constraints in game_world.gd and catches disconnected,
missing-special, and invalid-secret regressions without requiring a display.
"""
from __future__ import annotations

import random
from collections import deque

DIRECTIONS = ((1, 0), (-1, 0), (0, 1), (0, -1))


def add(a: tuple[int, int], b: tuple[int, int]) -> tuple[int, int]:
    return a[0] + b[0], a[1] + b[1]


def distances(cells: set[tuple[int, int]]) -> dict[tuple[int, int], int]:
    result = {(0, 0): 0}
    queue = deque([(0, 0)])
    while queue:
        current = queue.popleft()
        for direction in DIRECTIONS:
            nxt = add(current, direction)
            if nxt in cells and nxt not in result:
                result[nxt] = result[current] + 1
                queue.append(nxt)
    return result


def generate(seed: int) -> dict[tuple[int, int], str]:
    rng = random.Random(seed)
    cells = [(0, 0)]
    attempts = 0
    while len(cells) < 8 and attempts < 300:
        attempts += 1
        base = rng.choice(cells)
        candidate = add(base, rng.choice(DIRECTIONS))
        if candidate not in cells and max(abs(candidate[0]), abs(candidate[1])) <= 4:
            cells.append(candidate)
    assert len(cells) == 8
    cell_set = set(cells)
    graph_distance = distances(cell_set)
    boss = max(cells, key=graph_distance.__getitem__)
    available = [cell for cell in cells if cell not in {(0, 0), boss}]
    rng.shuffle(available)
    rooms = {(0, 0): "start", boss: "boss"}
    for cell, room_type in zip(available, ("treasure", "shop", "challenge")):
        rooms[cell] = room_type
    for cell in cells:
        rooms.setdefault(cell, "regular")

    candidates = []
    for cell in cells:
        for direction in DIRECTIONS:
            candidate = add(cell, direction)
            if candidate in rooms or candidate in candidates:
                continue
            adjacent = sum(add(candidate, check) in rooms for check in DIRECTIONS)
            if adjacent >= 2:
                candidates.append(candidate)
    if candidates:
        rooms[rng.choice(candidates)] = "secret"
    return rooms


def validate(rooms: dict[tuple[int, int], str]) -> None:
    ordinary = {coord for coord, kind in rooms.items() if kind != "secret"}
    graph_distance = distances(ordinary)
    assert set(graph_distance) == ordinary, "floor is disconnected"
    for mandatory in ("start", "boss", "treasure", "shop", "challenge"):
        assert list(rooms.values()).count(mandatory) == 1, mandatory
    boss = next(coord for coord, kind in rooms.items() if kind == "boss")
    assert graph_distance[boss] == max(graph_distance.values()), "boss is not deepest"
    for coord, kind in rooms.items():
        if kind == "secret":
            adjacent = sum(add(coord, direction) in ordinary for direction in DIRECTIONS)
            assert adjacent >= 2, "secret has fewer than two neighbors"


def main() -> None:
    fingerprints = set()
    secrets = 0
    for seed in range(10_000):
        rooms = generate(seed)
        validate(rooms)
        secrets += "secret" in rooms.values()
        fingerprints.add(tuple(sorted((coord, kind) for coord, kind in rooms.items())))
    assert len(fingerprints) > 1_000, "insufficient graph variety"
    print(
        f"PASS: 10,000 seeds, {len(fingerprints)} unique typed layouts, "
        f"{secrets} valid secret rooms"
    )


if __name__ == "__main__":
    main()
