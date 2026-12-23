# LXTS

LXTS helps you catch concurrency bugs in TypeScript. You describe what each
operation should do on its own. LXTS runs those operations concurrently
against your code and checks whether any sequence of calls could explain
the results.

For example, suppose two requests each increment a counter that starts at
zero. If both read zero and write back 1, both requests can succeed while
one update gets lost. LXTS catches the bug because the counter should reach
2 whichever request goes first.

[Follow the quickstart](https://ethmcc.github.io/lxts/quickstart/) to
reproduce the lost update and verify the fix.

## Test a shared counter

Use Node.js 24 or newer. In your TypeScript project, install LXTS,
fast-check, and Vitest.

```sh
npm install --save-dev @ethmcc/lxts@alpha fast-check@3 vitest@3
```

Save the following test as `counter.test.ts`. The **contract** describes
one increment. It adds 1 to the counter and returns the new value. The test
gives two workers the same counter and asks each to increment it once.

```ts
import { checkWorkload, defineContract, invocationsFor, operationFor } from "@ethmcc/lxts";
import fc from "fast-check";
import { expect, it } from "vitest";

class Counter {
  value = 0;
  increment() {
    return ++this.value;
  }
}

const op = operationFor<Counter, number>();
const contract = defineContract({
  initial: () => 0,
  operations: {
    increment: op({
      args: fc.constant([] as const),
      execute: (counter) => counter.increment(),
      transition: (state) => ({ state: state + 1, result: state + 1 }),
    }),
  },
  observe: {
    execute: (counter: Counter) => counter.value,
    expected: (state) => state,
  },
});

it("preserves both increments", async () => {
  const call = invocationsFor(contract);
  const result = await checkWorkload(
    contract,
    { prepare: [], workers: [[call.increment()], [call.increment()]] },
    { setup: () => ({ subject: new Counter() }) },
  );
  expect(result.status).toBe("verified");
});
```

Run the test with Vitest.

```sh
npx vitest run counter.test.ts
```

The test passes. One worker gets 1, the other gets 2, and the final value
is 2. The contract lets either worker go first, so you don't have to write
a separate assertion for each order.

## Test your own code

- [Define a contract](https://ethmcc.github.io/lxts/contracts/) for the operations your application supports.
- [Run a workload](https://ethmcc.github.io/lxts/workloads/) to test a specific combination of calls.
- [Run a campaign](https://ethmcc.github.io/lxts/campaigns/) to generate combinations and simplify failing cases.
- [Use the Vitest integration](https://ethmcc.github.io/lxts/vitest/) to add generated tests to your suite.

The [API reference](https://ethmcc.github.io/lxts/api-reference/) lists
the available options, return types, and errors.

## Alpha status and license

LXTS is under active development, and its public API may change substantially
between releases. The source repository is private, and external code
contributions are not currently accepted.

Use is governed by the [PolyForm Internal Use License 1.0.0](LICENSE).
That license permits internal business use and modifications for permitted
purposes, but it does not permit recipients to distribute the software.
It has no stated expiration.
