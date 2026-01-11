# Pathlab

A simple project to learn Zig and systems-level programming. Parses StarCraft 1 maps from the [Moving AI benchmark](https://movingai.com/benchmarks/sc1).

## Progress

- [x] Parse maps
- [ ] Parse scenarios
- [ ] Solve with simple A*
- [ ] Create bench for one/many maps
- [ ] Solve with JPS (Jump Point Search)
- [ ] Improve data layouts? SIMD? ML?

## Setup

```
zig build
```

## Commands

Verify all maps parse correctly:
```
zig build run -- verify-maps
```

Run tests:
```
zig build test --summary all
```
