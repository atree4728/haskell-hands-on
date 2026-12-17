# Haskell Hands-on

## Setup

Install GHC and cabal with [GHCup](https://www.haskell.org/ghcup/), then:

```sh
ghcup install ghc 9.12.4
cabal update
cabal build --only-dependencies
```

## Exercises

Fill in the `TODO`s in `src/`.

1. `src/RLE.hs`: run-length encoding
2. `src/PointFree.hs`: point-free puzzles
3. `src/Expr.hs`: expression evaluator

```sh
cabal test                           # all exercises
cabal test --test-options='-p rle'   # one exercise
cabal test -fsolutions               # test solutions/
```
