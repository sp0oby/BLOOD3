# Blood3 without a browser

`blood3.node`, in `node/`, is for command-line tools, bots, indexers and servers. It asks a chain things with plain calls that wait for their answer. It uses the same `Chain`, `Read`, `Write`, `Search` and generated contracts as a page. It never holds a key. Pages don't pull it in.

## Use it

Add `Dep { name: "blood3.node", caps: [.Clock, .Fs, .Net, .Process, .Random, .Scheduler] }`. `examples/collection/package.blood` has the whole list. Then, in `main`:

```blood
provide { std.sys.Host } {
    let chain = blood3.ethereum("https://your-rpc.example").backed_by(["https://another.example"])
    provide { std.tasks.PoolTasks, tls.Unaudited, http.DnsLookup, http.Client.Reactor(blood3.node.web_config(chain)), blood3.node.Wire.Web } {
        let node = blood3.node.Node.new(chain)
        try { std.sys.Stdio.eprintln("${node.block_number()?}"); 0 } catch { e => { std.sys.Stdio.eprintln(e.words()); 1 } }
    }
}
```

Your own functions say `needs { blood3.node.Wire, std.sys.Clock } fails { blood3.node.Trouble }`.

Two programs to copy, in `examples/collection/`:

```sh
blood run collection.holders.main -- RPC CHAIN_ID CONTRACT FIRST_BLOCK owners.csv
blood run collection.mints.main -- RPC CHAIN_ID CONTRACT
```

## Ask

```blood
node.get(shop.price())?                    // what the contract says
node.get(shop.price(), .Some(19_000_000))? // what it said then, from an archive RPC
node.get_all(reads)?                       // many of one kind, in one request
node.balance(who)?
```

Different kinds together:

```blood
let b = blood3.node.batch()
let price = b.add(shop.price())
let left = b.add(shop.left())
let got = node.send_batch(b)?
got.of(price)?
got.of(left)?
```

Also `block_number`, `newest`, `block(n)`, `transaction(hash)`, `receipt(hash)`, `code`, `slot`, `nonce`, `gas`, `fees`, `fee`, and `ask_raw(method, params)` for anything else.

`node.simulate(write, from)?` tries a transaction without sending it. If the contract would refuse, it fails with `Trouble.Refused { data }`, and the generated `reason(data)` says why.

What can go wrong is a `Trouble`: `Unreachable`, `WrongChain`, `Refused`, `NotEnough`, `Denied`, `TooBig`, `Odd`, `WrongContract`, `BadArguments`, `TooDear`, `Reorganised`, `NotYet` or `FailedOnChain`. `words()` puts it in words. It never has an RPC's address in it, because that may hold a key.

**RPCs.** Backups work by the page's rules: an outage moves everything to the next RPC, which stays. A contract saying no doesn't. After a whole round it waits a quarter of a second, then twice that, or as long as the RPC asks, and gives up after three rounds or a minute. Every RPC has to say it's on the right network before it's used. `Settings` changes the limits.

## Past events

```blood
node.past(nft.transfer_search(.None, .None, .None), .Block { n: 19_000_000 })?
```

It asks for less when an RPC refuses, runs out of time or sends too much. Events that don't match the question are an error, not something to skip.

## Follow the chain

```blood
let watch = blood3.node.Watch.parse(saved) ?? blood3.node.Watch { next: node.block_number()? }
loop {
    for m in node.new_events(mut watch, mints)? { /* deal with it */ }
    // save watch.text()
    std.time.sleep(std.time.seconds(5))
}
```

`new_blocks` is the same for blocks. A block counts once it has 12 on top of it, or as many as you set in `confirmations`. If the chain changes deeper than that, the next call fails with `Reorganised { block }`: undo what you recorded from a while before that block, then `watch.rewind(...)` to there. Save the position after you've dealt with the events. If the program stops in between, you'll see some twice, but miss none.

## Send

```blood
let u = node.prepare(shop.buy(item).paying(wei), from)?
u.json()    // for a signer that takes JSON
u.bytes()   // the unsigned EIP-1559 bytes
u.digest()  // the hash to sign
```

The signer is somewhere else. When the signature comes back:

```blood
let raw = u.signed(signature)     // None unless `from` signed exactly this
let hash = node.send_raw(raw)?    // or any signed transaction you were given
let receipt = node.wait_for(hash, 120_000, 3)?
```

`wait_for` fails with `NotYet` when the time is up, and with `FailedOnChain` if the transaction failed. `prepare` tries the transaction first and checks the balance. In case an RPC makes one up, it refuses fees above `Settings.dearest`, 10,000 gwei, and suggested tips above `Settings.dearest_tip`, 100 gwei. Raise the second for a chain where tips run higher, or set your own with `.fees(most, tip)`.

To sign with a key this program holds, see [Keys](keys.md#with-the-scripts-client).

## Check who signed

```blood
blood3.node.message_signer(text, signature)  // Option<Address>
blood3.node.typed_signer(typed, signature)
node.is_signed(who, digest, signature)?      // contract wallets too
```

Only 65 bytes, `v` of 27 or 28 and a low `s` are accepted.

Sign in with Ethereum, on the server:

```blood
let now = blood3.node.clock()
if !nonces.take(mine, now) { return .None }
let door = blood3.node.Door { site: "https://example.com", chain_id: 1, nonce: mine, now }
let m = blood3.node.check_sign_in(text, signature, door)?   // m.who has signed in
```

`nonces` is one `Nonces.new()` for the whole server, and `mine` is the nonce from `nonces.give(now)` that you put in this visitor's own session. Take it from there, not from the message. `node.check_sign_in(...)` also takes contract wallets (ERC-1271), including ones that aren't on the chain yet (ERC-6492). For those, your RPC's word is all there is, and a dishonest one could let anyone in.

## Tests

`Wire.Pretend([...])` stands in for an RPC, and `std.sys.Clock.Test` for the clock:

```blood
provide { blood3.node.Wire.Pretend([blood3.node.canned("eth_chainId", "\"0x1\""), blood3.node.canned_read(shop.price(), blood3.answer_number(5))]), std.sys.Clock.Test } {
    assert blood3.node.Node.new(chain).get(shop.price())? == uint.U256.from_u64(5)
}
```

## Limits

- **HTTPS isn't audited.** There's no C library here, so https uses `tls.Unaudited`, Blood's own. It speaks TLS 1.3 only, nobody has audited it, and Blood says to use it only for tests. It checks certificates against the system's list. Don't rest a login through a contract wallet on it: run a node on the same machine, or a proxy there that does the https.
- It doesn't use `HTTPS_PROXY`, and it follows no redirects.
- It polls. There are no WebSocket subscriptions.
- An RPC can still leave events out, or answer wrongly in a believable way.
- `fee` doesn't know about the extra charge rollups add for the main chain.
- No blob transactions, access lists or EIP-7702.
- `signed` and sign-in refuse signatures whose `v` is 0 or 1, which a few old hardware wallets make.
- `past` keeps everything it finds in memory.
- `Nonces` is in memory too. It's lost on a restart, and several servers can't share one.
