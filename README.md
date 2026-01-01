# Cache Coherence Engine — MSI

A **Verilog** implementation of a realistic **2-level cache hierarchy (L1 + L2 + Main Memory)** with a complete **MSI (Modified/Shared/Invalid) cache coherence protocol** using **bus-based snooping**. Includes **8+ directed testbenches**, detailed logs, and waveform-based verification in **GTKWave**.  

---

## Overview
This project models the full data path **CPU → L1 → L2 → Main Memory**. On every request, the CPU checks **L1** first; on an L1 miss the request is forwarded to **L2**; if L2 also misses, the line is fetched from **Main Memory** and refilled up the hierarchy. The design supports write-back caching, write-allocate on write misses, LRU replacement, and coherence correctness via MSI state tracking per cache line.

---

## Cache Configuration (Final)
| Component | Associativity | Sets | Total Lines | Line Size | Policy | Capacity |
|---|---:|---:|---:|---:|---|---:|
| **L1 Cache** | 2-way | 4 | 8 | 16B | Write-back + Write-allocate + LRU | 128B |
| **L2 Cache** | 4-way | 16 | 64 | 16B | Write-back + Write-allocate + LRU | 1KB |
| **Main Memory** | — | — | — | 4B (word) | Synchronous | 4KB (1024 words) |

> Note: For simplicity, the implementation stores **1×32-bit word per line** while keeping a **16B line size** model (scalable to 4 words/line).

---

## MSI Coherence Protocol
Each cache line is tracked in one of three states:

- **I (Invalid):** line not valid  
- **S (Shared):** read-only line (may exist in multiple caches)  
- **M (Modified):** exclusive + dirty (must flush/write back on certain snoops/evictions)

### Bus Commands
- **BusRd**: read request (line becomes **Shared**)  
- **BusRdX**: read-exclusive request (line becomes **Modified**)  
- **BusUpgr**: upgrade **Shared → Modified** (no data transfer)

Coherence is enforced via **bus snooping** and per-line MSI state transitions.

---

## Verification & Testbenches
The repository includes **8+ directed testbenches** covering:
- **L1 hit / miss** behavior and warm-line hits
- **L2 hit** servicing after L1 miss
- **Full miss path**: L1 miss → L2 miss → Memory fetch → refill
- **Dirty evictions & writebacks**: L1 → L2 and cascaded L2 → Memory
- **End-to-end persistence checks** (data survives evictions)
- **MSI conflict/coherence scenarios** (state transitions + snoops + bus commands)

Waveforms (`.vcd`) and logs are generated for each test to validate expected behavior.

---

## How to Run (Icarus Verilog + GTKWave)
### Prerequisites
- `iverilog`
- `gtkwave`
- `make`

### Run (example)
```bash
cd sim
make midsem           # runs the top hierarchy test
gtkwave waves_midsem.vcd
# Cache-Coherence-Engine---MSI
# Cache-Coherence-Engine---MSI
# Cache-Coherence-Engine---MSI
# Cache-Coherence-Engine---MSI
