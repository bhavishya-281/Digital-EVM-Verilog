# Architecture

```mermaid
flowchart LR
  B[4 push buttons] --> S[2-flop synchronizers]
  S --> D[4 stable-state debounce counters]
  D --> P[Priority encoder]
  P --> V[Vote counters]
  P --> C[Candidate select]
  M[Mode] --> V
  M --> O[Tally output mux]
  V --> O
  C --> O
```

## Ports and behavior

| Port | Width | Meaning |
|---|---:|---|
| clk | 1 | System clock |
| rst_n | 1 | Active-low reset |
| mode | 1 | 0 vote, 1 tally |
| buttons | 4 | Asynchronous active-high pushbuttons |
| tally | 32 | Selected count, zero in vote mode |
| vote_valid | 1 | One-cycle accepted-vote indication |
| selected | 2 | Last accepted candidate selection |

Mode is assumed synchronized to clk. HOLD_CYCLES must be at least 1 and fit in CW bits (default CW=31); actual debounce duration is HOLD_CYCLES / clock frequency. The testbench reduces it to four cycles.

## Intended checks (not executed here)
- Short glitches ignored; a held button counts once.
- Simultaneous candidate 0 and 1 presses choose 0 only.
- Read mode has no vote side effect.
- Tally values match the expected vote history.

## Limitations
Saturation is intentional; votes are volatile across reset. Buttons recognized on different cycles can each register, even when holds overlap. To deploy on hardware, provide board-specific constraints and verify switch synchronization, clock rate, physical security and timing.
