# Usage
```bash
uv run main.py <binaries >
```

# Result

Machine: Mac Mini 2020, Apple M1, 16 GB

OS: macOS 15.6.1

| Place | Language       | Size      | Wall Time (ms) | User Time (ms) | Sys Time (ms) | Max RSS (MiB) | Context Switches (vol/invol) | Page Faults |
|-------|----------------|-----------|----------------|----------------|---------------|---------------|-------------------------------|-------------|
| 1     | C              | 32.7 KiB  | 38.378         | 10.000         | 20.000        | 306.2         | 24 / 0                        | 2           |
| 2     | Objective-C    | 32.7 KiB  | 39.278         | 10.000         | 20.000        | 307.6         | 19 / 0                        | 3           |
| 3     | Swift Low      | 51.7 KiB  | 55.726         | 20.000         | 20.000        | 345.7         | 24 / 0                        | 4           |
| 4     | Zig            | 84.4 KiB  | 65.247         | 30.000         | 20.000        | 344.3         | 15 / 0                        | 4           |
| 5     | Swift High     | 53.5 KiB  | 123.062        | 60.000         | 30.000        | 345.8         | 105 / 0                       | 4           |
```
---
name: c/main
size: 32.7 KiB
wall time: 38.378 ms
user time: 10.000 ms
sys time: 20.000 ms
max rss: 306.2 MiB
context switches: 24 vol / 0 invol
page faults: 2
---
name: highswift/main
size: 53.5 KiB
wall time: 123.062 ms
user time: 60.000 ms
sys time: 30.000 ms
max rss: 345.8 MiB
context switches: 105 vol / 0 invol
page faults: 4
---
name: lowswift/main
size: 51.7 KiB
wall time: 55.726 ms
user time: 20.000 ms
sys time: 20.000 ms
max rss: 345.7 MiB
context switches: 24 vol / 0 invol
page faults: 4
---
name: objc/main
size: 32.7 KiB
wall time: 39.278 ms
user time: 10.000 ms
sys time: 20.000 ms
max rss: 307.6 MiB
context switches: 19 vol / 0 invol
page faults: 3
---
name: zig/zig-out/bin/main
size: 84.4 KiB
wall time: 65.247 ms
user time: 30.000 ms
sys time: 20.000 ms
max rss: 344.3 MiB
context switches: 15 vol / 0 invol
page faults: 4
```

# Notice
I did almost everything using an AI because I'm lazy and not that smart. Enjoy.
And don't ask me about why this named 3dperf.