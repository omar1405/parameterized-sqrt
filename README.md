# Integer square root in Verilog

A sequential integer square root: a 20-bit unsigned input gives its 10-bit floor square root. A finite-state control unit drives a datapath that finds one result bit per step, most significant bit first (the digit-by-digit, or restoring, method).

## Files

| File | Contents |
|---|---|
| `rs_cudu_v2.v` | top level: control unit + datapath |
| `rs_cu_v1.v` | control unit, a 9-state FSM |
| `rs_du_v2.v` | datapath: radicand, partial remainder, trial subtraction and result registers |
| `tb_rs_cudu_v2.v` | self-checking testbench |

## Interface

| Port | Dir | Width | Description |
|---|---|--:|---|
| `clock` | in | 1 | clock, rising edge |
| `reset` | in | 1 | asynchronous reset, active high |
| `sqrt_start` | in | 1 | one-cycle pulse that loads `data_in` and starts |
| `data_in` | in | 20 | radicand |
| `sqrt_done` | out | 1 | one-cycle pulse when `data_out` is valid |
| `data_out` | out | 10 | floor(sqrt(`data_in`)) |
| `SQRTstate` | out | 4 | FSM state, for debugging |

`sqrt_done` arrives 48 clock cycles after `sqrt_start`: 3 states for the first result bit, then 5 for each of the other 9.

## How it works

For each result bit, from bit 9 down to bit 0, the datapath brings down the next two bits of the radicand into the partial remainder and subtracts the trial value `{q, 01}`, where `q` is the result found so far. If the subtraction does not go negative, the result bit is 1 and the remainder keeps the difference; otherwise the bit is 0 and the remainder is restored.

## Running the test

With [Icarus Verilog](https://github.com/steveicarus/iverilog):

```sh
iverilog -o sqrt.vvp tb_rs_cudu_v2.v rs_cudu_v2.v rs_cu_v1.v rs_du_v2.v
vvp sqrt.vvp
```

The testbench checks 23,079 inputs (20,000 random values, every perfect square and its neighbours, and the extremes) against the exact result and ends with:

```text
23079 inputs, 0 errors, 48 cycles from start to done
PASS
```

## History

Written in February 2023 at Universiti Teknologi Malaysia. In 2026 I added the testbench, which found a bug: the datapath read the sign of each trial subtraction from the top bit of the result, which is wrong once the partial remainder is large. About a quarter of random 20-bit inputs gave a wrong root, all of them above 2^19. The datapath now keeps the borrow of the subtraction as the sign. Despite the repository name, the width is fixed at 20 bits.

---

Omar Elsayed · [omarelsayed1.com](https://omarelsayed1.com)
