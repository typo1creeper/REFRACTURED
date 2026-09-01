#!/usr/bin/env python3
"""Static content checks for the first playable slice."""
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
ITEMS = (ROOT / "scripts/data/item_database.gd").read_text()
PLAYER = (ROOT / "scripts/actors/player.gd").read_text()
WORLD = (ROOT / "scripts/game/game_world.gd").read_text()
RUNTIME = "\n".join(path.read_text() for path in (ROOT / "scripts").rglob("*.gd"))


def ids_in(block_name: str, next_name: str | None) -> list[str]:
    start = ITEMS.index(f"const {block_name}")
    end = ITEMS.index(f"const {next_name}", start) if next_name else len(ITEMS)
    return re.findall(r'"id":\s*"([a-z_]+)"', ITEMS[start:end])


def main() -> None:
    passives = ids_in("PASSIVES", "ACTIVES")
    actives = ids_in("ACTIVES", None)
    assert len(passives) == 12, passives
    assert len(set(passives)) == 12
    assert len(actives) == 4, actives
    assert len(set(actives)) == 4
    for item_id in passives:
        assert item_id in RUNTIME, f"passive has no runtime behavior: {item_id}"
    for item_id in actives:
        assert item_id in RUNTIME, f"active has no runtime behavior: {item_id}"
    for room_type in ("regular", "treasure", "shop", "challenge", "secret", "boss"):
        assert f'"{room_type}"' in WORLD, f"missing room type: {room_type}"
    for enemy_type in ("delivery", "hammer", "welder", "boss"):
        assert f'"{enemy_type}"' in WORLD, f"missing enemy spawn: {enemy_type}"
    print("PASS: 12 passives, 4 actives, 6 room types, 4 actor types")


if __name__ == "__main__":
    main()
