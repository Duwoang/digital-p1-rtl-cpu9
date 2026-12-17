# Exp 1: flip-flop equations (derived by hand from the handout's state diagram)

Notation: `~` is NOT, `&` is AND, `|` is OR, `w` is the input, `Resetn` is the synchronous active-low reset (SW0).
Bit names follow the handout: `y0 = A, y1 = B, ..., y8 = I`. Each equation is the D input of one flip-flop (`y_k+` is the next value).
Source: derived by hand; AI tools were only used to cross-check the state transition table.

## Table 1: one-hot (A = `000000001`)

```
y0+ = ~Resetn
y1+ = Resetn & ~w & (y0 | y5 | y6 | y7 | y8)
y2+ = Resetn & ~w & y1
y3+ = Resetn & ~w & y2
y4+ = Resetn & ~w & (y3 | y4)
y5+ = Resetn &  w & (y0 | y1 | y2 | y3 | y4)
y6+ = Resetn &  w & y5
y7+ = Resetn &  w & y6
y8+ = Resetn &  w & (y7 | y8)
z   = y4 | y8
```

## Table 2: modified one-hot (A = `000000000`, y0 = 1 in every state other than A)

Only 3 equations change; the rest are the same as Table 1.

```
y0+ = Resetn
y1+ = Resetn & ~w & (~y0 | y5 | y6 | y7 | y8)
y5+ = Resetn &  w & (~y0 | y1 | y2 | y3 | y4)
z   = y4 | y8        (y4 is 1 only in E and y8 only in I, so y0 is not needed)
```

## Differences between the two tables

- Table 1: "in state A" is `y0`; the next state is never A except on reset, so `y0+ = ~Resetn`.
- Table 2: "in state A" is `~y0`; every next state (except on reset) has `y0 = 1`, so `y0+ = Resetn`.
- Table 1 needs a reset to reach a valid state (all zeros is not a state). In Table 2, all zeros is state A.
