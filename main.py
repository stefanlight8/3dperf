import os
import sys
import time
import subprocess
from dataclasses import dataclass
from pathlib import Path
from typing import Final

import humanize

TIME_BIN: Final[str] = "/usr/bin/time"


@dataclass
class TimeStats:
    user_time: float = 0.0
    sys_time: float = 0.0
    max_rss: int = 0
    ctx_vol: int = 0
    ctx_invol: int = 0
    page_faults: int = 0


@dataclass(frozen=True)
class Report:
    name: str
    size: int
    wall_time: float
    user_time: float
    sys_time: float
    max_rss: int
    ctx_vol: int
    ctx_invol: int
    page_faults: int


def parse_time_output(stderr: str) -> TimeStats:
    stats = TimeStats()

    for line in stderr.splitlines():
        line = line.strip()
        if not line:
            continue
        if "user" in line or "sys" in line:
            tokens = line.split()
            it = iter(tokens)
            while True:
                try:
                    val = float(next(it))
                    label = next(it).lower()
                except StopIteration:
                    break
                if label == "user":
                    stats.user_time = val
                elif label == "sys":
                    stats.sys_time = val
            continue

        parts: list[str] = line.split(None, 1)
        if len(parts) != 2:
            continue
        try:
            value: int = int(parts[0])
        except ValueError:
            continue
        key: str = parts[1].lower()

        if "maximum resident set size" in key:
            stats.max_rss = value
        elif "voluntary context switches" in key:
            stats.ctx_vol = value
        elif "involuntary context switches" in key:
            stats.ctx_invol = value
        elif "page faults" in key:
            stats.page_faults = value

    return stats


def run_binary(path: Path) -> Report:
    if not path.exists():
        raise FileNotFoundError(path)

    size: int = path.stat().st_size
    display_name: str = os.path.relpath(path, Path.cwd())

    start_wall: float = time.perf_counter()
    proc = subprocess.run(
        [TIME_BIN, "-l", str(path)],
        stdout=subprocess.DEVNULL,
        stderr=subprocess.PIPE,
        text=True,
        check=False,
    )
    end_wall: float = time.perf_counter()

    stats: TimeStats = parse_time_output(proc.stderr)

    return Report(
        name=display_name,
        size=size,
        wall_time=end_wall - start_wall,
        user_time=stats.user_time,
        sys_time=stats.sys_time,
        max_rss=stats.max_rss,
        ctx_vol=stats.ctx_vol,
        ctx_invol=stats.ctx_invol,
        page_faults=stats.page_faults,
    )


def print_report(r: Report) -> None:
    print("---")
    print(f"name: {r.name}")
    print(f"size: {humanize.naturalsize(r.size, binary=True)}")
    print(f"wall time: {r.wall_time * 1000:.3f} ms")
    print(f"user time: {r.user_time * 1000:.3f} ms")
    print(f"sys time: {r.sys_time * 1000:.3f} ms")
    print(f"max rss: {humanize.naturalsize(r.max_rss, binary=True)}")
    print(f"context switches: {r.ctx_vol} vol / {r.ctx_invol} invol")
    print(f"page faults: {r.page_faults}")


def main() -> None:
    if len(sys.argv) < 2:
        print("usage: bench.py <binary1> <binary2> ...", file=sys.stderr)
        sys.exit(1)

    for arg in sys.argv[1:]:
        try:
            report: Report = run_binary(Path(arg))
            print_report(report)
        except Exception as exc:
            print(f"error running {arg}: {exc}", file=sys.stderr)


if __name__ == "__main__":
    main()
