# LXTS

LXTS is a TypeScript library for testing concurrent implementations. Describe
the operations your application supports and their expected sequential
behavior, then run those operations concurrently against your implementation.
LXTS checks whether the observed execution is consistent with that behavior.
Use it in your test suite to catch concurrency issues such as lost updates and
unexpected operation results.

> **Alpha software.** LXTS is under active development, and its public API may
> change substantially between releases. The source repository is private, and
> external code contributions are not currently accepted. Use is governed by
> the [PolyForm Internal Use License 1.0.0](LICENSE). That license permits
> internal business use and modifications for permitted purposes, but it does
> not permit recipients to distribute the software. It has no stated expiration.

## Install

```sh
npm install -D https://github.com/ethmcc/lxts/releases/download/v0.0.1-alpha.0/ethmcc-lxts-0.0.1-alpha.0.tgz
```

LXTS installs [fast-check](https://fast-check.dev/docs/introduction/getting-started/)
as a runtime dependency. Install `vitest` as a development dependency to use
the optional `@ethmcc/lxts/vitest` integration.

## Define a contract

A contract describes valid operations and how each operation changes a simple
sequential model. For example, a counter contract can describe increments and
reads. LXTS uses that contract to generate workloads and compare observed
results with a legal sequential ordering.

```ts
import { defineContract, operationFor } from "@ethmcc/lxts";
import fc from "fast-check";

interface Counter {
  increment(amount: number): void | Promise<void>;
  get(): number | Promise<number>;
}

const counterOperation = operationFor<Counter, number>();
const increment = counterOperation({
  args: fc.tuple(fc.integer({ min: 1, max: 3 })),
  execute: (counter, [amount]) => counter.increment(amount),
  transition: (state, [amount]) => ({ state: state + amount, result: undefined }),
});
const get = counterOperation({
  args: fc.constant([] as const),
  execute: (counter) => counter.get(),
  transition: (state) => ({ state, result: state }),
});

export const counterContract = defineContract({
  initial: () => 0,
  operations: { increment, get },
  observe: {
    execute: (counter: Counter) => counter.get(),
    expected: (model) => model,
  },
});
```

## Run the contract with Vitest

```ts
import { testContract } from "@ethmcc/lxts/vitest";
import { counterContract } from "./counter.js";
import { CounterStore } from "./counter-store.js";

testContract("counter", counterContract, {
  setup: () => ({ subject: new CounterStore() }),
});
```

The integration registers sequential and concurrent checks. You can also call
`checkWorkload` or `checkContract` directly from `@ethmcc/lxts` to run explicit or
generated workloads.

## What the result means

A verified result means the completed observed history has at least one legal
sequential ordering consistent with the contract and real-time precedence
constraints. It does not prove correctness for every possible workload or
schedule. Workload generation and verification are bounded; if the search limit
is reached, the result is inconclusive rather than a pass or a proven defect.
Replay checks a saved history and does not rerun the original schedule.

## Development

Use Node.js 24 or newer and pnpm 12.23.0. From the repository root:

```sh
pnpm install --frozen-lockfile
pnpm check
pnpm typecheck
pnpm test
pnpm build
```
