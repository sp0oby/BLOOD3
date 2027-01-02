# Many reads and several transactions

## Many reads in one call

Reads that are due together now go out as one `eth_call` to Multicall3. Pages don't change. Every [named network](tokens.md#networks) does it by itself, except Abstract. For a chain of your own, say so:

```blood
let mine = blood3.Chain { id: 31337, name: "Mine", rpc: "http://127.0.0.1:8545" }.with_multicall()
```

`with_multicall(at)` takes another address, for the few chains that have it elsewhere. `Chain.multicall` is the field behind it, and `blood3.MULTICALL3` is the usual address.

What a page sees is the same as before. A read that fails inside a group is asked again alone, now and from then on, so a revert, an empty answer and a missing contract mean what they always did. Reads are grouped as they leave for the browser, after `Page.pretend` has had its say, so `pretend` and `Call.asks` only ever see single reads.

- A group holds up to 40 reads and 16 KB. Anything over that goes in another group, or alone.
- A group only asks one contract. Multicall3 makes ordinary calls one after another, so a contract that's asked first could change what the next one answers. If you trust every contract the page reads, `chain.with_mixed_reads()` puts them in one group, which suits a page that asks twenty tokens for a balance.
- ENS lookups, balances, fees, event searches and rehearsals are never grouped.
- If Multicall3 isn't there, the reads go out one by one and that RPC isn't asked to group again until the page is reloaded. The same happens when two groups in a row are refused, or when reads work alone right after their group got no answer. No error is shown.

Measured in Chrome against anvil, for a page with 12 reads. The first load and a refresh are the same:

| | Before | Now |
| --- | --- | --- |
| RPC that takes batches | 1 HTTP call, 12 requests inside | 1 HTTP call, 1 request |
| RPC that refuses batches | 13 HTTP calls | 2 HTTP calls |
| No Multicall3, first load | 1 and 13 HTTP calls | 2 and 15 HTTP calls, then as before |

Limits:

- Inside a group the contract sees Multicall3 asking, not the zero address. A read that reverts because of that is asked again alone. One that quietly answers differently by `msg.sender` isn't noticed: leave `multicall` out for such a contract.
- A page's code grows by about 30 KB for both features together.

## Several transactions at once

`send` works as before, one at a time. `start` can be used again as soon as the wallet is free, while earlier ones wait for the network.

```blood
// In `on`:
"buy" => { let _ = link.start(shop.buy(id), "Item ${event.value}") },
"tidy" => link.forget_finished(),

// In `view`:
let list = html.each(link.jobs(), { j => html"<li>${j.label}: ${if j.is_open() { "on its way" } else { "finished" }} ${link.why_job(j)}</li>" })
let button = html"<button data-on='buy' ${html.flag("disabled", !link.can_start())}>Buy</button>"
```

| | |
| --- | --- |
| `link.start(write, label) -> Option<u64>` | Starts one and returns its id. `None` if the wallet is busy, or `link.failure()` says why |
| `link.can_start() -> bool` | The wallet has nothing open |
| `link.jobs() -> Vec<Job>`, `link.job(id)` | Every transaction, oldest first |
| `link.forget_job(id)`, `link.forget_finished()` | Take finished ones off the list |
| `link.why_job(job) -> str` | Why it failed, in words |
| `link.swap() -> Option<Swap>` | What took the place of the one in `tx` |

A `Job` has `id`, `label`, `tx`, `failure`, `hash`, `created`, `swap` and `chain`. `tx()`, `created()`, `failure()` and `is_busy()` follow the newest one. `clear()` puts that away, but one from `start` stays on the list until it's forgotten.

Limits:

- The list holds 32. The oldest finished one makes room. If all 32 are open, `start` returns `None`.
- It isn't kept when the page is reloaded.
- Each one is tried against the newest block first. One that needs an earlier one to have gone through, such as a deposit after an `approve`, is refused until that's mined.
- `sign` and `send` still wait while the newest transaction is open.

## Sped up, cancelled or changed in the wallet

When the sender's nonce is used and there's no receipt, Blood3 finds the block where that happened and reads what's in it. It asks how many transactions the account had sent at past blocks, halving the gap each time, so it usually reads one whole block. If the RPC doesn't keep the past, it reads the newest 12 blocks instead.

- **Sped up**: same address, coins and data. It counts as the same transaction. `tx` ends as `Done` with the new hash, and `swap.how` is `SameThing`.
- **Cancelled**: nothing, sent to the sender itself. The failure is `Replaced`, and `swap.how` is `Cancelled`.
- **Something else**: the failure is `Replaced`, and `swap.how` is `SomethingElse`. `swap.hash` is what to link to.
- **Not found**: the failure is `Replaced` with no `swap`, as before.

`link.why()` has words for each. `Failure` and `Tx` have no new cases, so a `match` over them still compiles.

Limits:

- The RPC has to have seen the first transaction at least once, since that's where its nonce comes from. One sent through a private mempool and then replaced is waited for, as before.
- An RPC can lie about this as it can about a receipt. It can't make the page ask without end or stop it.
