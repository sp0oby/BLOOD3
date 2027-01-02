<div align="center">

<img alt="Blood3" src="docs/blood3.svg" width="440">

**web3, but [Blood](https://github.com/anomalyco/blood). Typed contracts, browser wallets, and the page itself.**

[Quick start](#quick-start) · [Make your own](#make-your-own) · [Typed contracts](#typed-contracts) · [Connect button](#a-connect-button) · [Tokens](#tokens-and-chains) · [Scripts](#scripts-and-servers) · [Security](#security) · [Limits](#limits) · [Credits](#credits)

</div>

> [!WARNING]
> **Blood3 is early (`0.6.0`) and will change, with no backward compatibility before `1.0`.**
> It targets Blood `0.0.30`, which is pre-alpha. No professional has audited it: see [Security](#security). Try everything on a testnet first.

Blood3 does for Blood what viem and wagmi do for TypeScript. You write one Blood file, and it compiles to a static site that talks to any EVM chain. The same contracts work in scripts, bots and servers.

```blood
fn view(mut p: Shop, mut link: blood3.Link) -> html.Html {
    let price = if link.get(SHOP.price()) is .Some(wei) { blood3.format_ether(wei) } else { "..." }
    html"<p>$price ETH</p><button data-on='buy'>Buy</button><p>${link.why()}</p>"
}

fn on(mut p: Shop, mut link: blood3.Link, event: blood3.Event) {
    if link.get(SHOP.price()) is .Some(wei) { link.send(SHOP.buy(uint.U256.from_u64(1)).paying(wei)) }
}
```

## What's inside

- **Contracts with types.** One command turns an ABI into Blood functions, structs, events and errors. A wrong argument, or coins sent to a function that can't take them, doesn't compile.
- **A connect button.** Wallets, phones, networks, ENS name, balance and sign-in, in your own colors. One line to add.
- **Tokens and 38 networks, ready made.** ERC-20, ERC-721 and ERC-1155 without an ABI, and chains by name.
- **Reads that look after themselves.** Ask for a value where you show it. Blood3 groups the questions through Multicall3, remembers the answers and refreshes them.
- **A rehearsal before every transaction.** It runs against the chain first. If it would fail, the wallet never opens and you get the contract's own error.
- **Several transactions at once.** Each has its own state. If someone speeds one up or cancels it in their wallet, the page follows.
- **Signing.** Messages, Sign in with Ethereum, and typed data such as gasless token approvals.
- **NFTs.** Turn a `tokenURI` into a name, a picture, traits and video, from IPFS, the web or fully on chain. ERC-721 and ERC-1155.
- **Backup RPCs.** When one stops answering, everything moves to the next, even halfway through a transaction.
- **Past events.** Search a contract's history and keep up with new blocks, whatever range your RPC allows.
- **Any browser wallet.** It finds wallets through EIP-6963 and can switch or add the network.
- **Wallets on a phone.** WalletConnect, written in Blood down to the encryption and the QR code.
- **ENS names, fees and several chains.** Show a name instead of an address, say what a transaction will cost, and read from more than one network.
- **The page in Blood.** You write no JavaScript files. Blood3 brings one script of about 150 lines, because browsers only let JavaScript talk to wallets.
- **Scripts and servers.** Read, watch, send and check sign-ins from a program, with no browser.
- **Tests without a browser.** Give a page pretend answers and press its buttons from a Blood test.
- **No keys in pages.** The wallet does all the signing. Programs can sign with a key of their own through a separate package, which refuses to compile into a page.
- **No C libraries.** Even the signature math is Blood, so there's nothing else to install.

## Made with it

Both of these are [BloodMint](https://github.com/sp0oby/BLOODMINT). The pages, the wallet connection and the transactions are all Blood:

| A mint page | The page that deploys and runs it |
| --- | --- |
| ![A mint page showing the newest pieces](docs/mint.png) | ![Buttons to open the sale, set prices and reveal the art](docs/owner.png) |

## The kit

| | |
| --- | --- |
| [BloodLips](https://github.com/sp0oby/BLOODLIPS) | Turns your layers into the collection: images, metadata, rarity |
| [BloodMint](https://github.com/sp0oby/BLOODMINT) | The contract, and the page people mint from |
| **Blood3** (this one) | The library underneath, for building any other page that talks to a chain |

To launch an NFT collection you only need the first two: BloodMint carries its own copy of this library.

You also need an IPFS service for the art, a browser wallet, and any static web host.

## Quick start

1. Install Clang and `wasm-ld`, then Blood `0.0.30`:

   | You're on | First |
   | --- | --- |
   | Ubuntu 24.04 or newer | `sudo apt install clang lld` |
   | Mac with Apple silicon, macOS 15 or newer | `xcode-select --install`, then `brew install lld` |
   | Windows | Blood's own Windows version is experimental. Install Ubuntu with `wsl --install`, then follow the Ubuntu line inside it |

   ```sh
   curl -fsSL https://blood-lang.org/install.sh | sh
   export PATH="$HOME/.blood/bin:$PATH"
   ```

   If you get a newer Blood than `0.0.30`, that's fine. This repo asks for `0.0.30`, and Blood offers to download it. Say yes, or run `blood toolchain install 0.0.30`.

2. Fork this repo, clone your fork, and run the example:

   ```sh
   git clone https://github.com/YOUR_NAME/BLOOD3
   cd BLOOD3
   blood run tip.main
   ```

3. Open `http://localhost:4173`. It's a tip jar on the Sepolia testnet, all in [`examples/tip/tip.blood`](examples/tip/tip.blood).

## Make your own

1. Copy `examples/tip` to `examples/yours`.
2. In its `package.blood`, change `tip` to `yours`. In the `.blood` file, change `namespace tip` and `entry: "tip.open"` the same way.
3. Run `blood pkg lock`, then `blood run yours.main`.
4. Change `view` for what the page shows, `on` for what its buttons do, and `LOOK` for its style.
5. Upload `dist/` to any static host.

Or paste this into your coding agent:

```text
Read AGENTS.md, README.md and examples/tip/tip.blood in this repo. Copy the example to examples/yours and turn it
into a page for my contract. Its ABI is in PATH. Make the typed contract with binder.main first,
and check your work with `blood check` and `blood test`.
```

<details>
<summary><b>Use it from another repo</b></summary>

Put this in your `package.blood`, along with the `entry` and `ffi` lines from [`examples/tip/package.blood`](examples/tip/package.blood), and run `blood pkg lock`. To use your fork instead, change the address and the commit:

```blood
deps: [
    Dep { name: "blood3", source: .Git { url: "https://github.com/sp0oby/BLOOD3.git", rev: "f843b769faa3fdc49b01fb47363a23a4de203e8b", path: "lib" } },
    Dep { name: "blood3.kit", source: .Git { url: "https://github.com/sp0oby/BLOOD3.git", rev: "f843b769faa3fdc49b01fb47363a23a4de203e8b", path: "kit" }, caps: [.Clock, .Fs, .Net, .Process, .Random, .Scheduler, .Stdio] },
    Dep { name: "html", source: .Blood },
    Dep { name: "uint", source: .Blood },
]
grants: [
    Grant { via: ["blood3.kit", "http"], source: .Blood, caps: [.Clock, .Fs, .Net, .Process, .Random, .Scheduler] },
    Grant { via: ["blood3.kit", "http", "schedule"], source: .Blood, caps: [.Clock] },
    Grant { via: ["blood3.kit", "http", "tls"], source: .Blood, caps: [.Fs] },
    Grant { via: ["blood3.kit", "http", "tls.io"], source: .Blood, caps: [.Fs, .Net] },
]
```

The library itself has no access to files, the network or anything else. The kit has it because it builds and serves the site.

</details>

## A connect button

```blood
struct Shop { wallet: blood3.connect.Connect = blood3.connect.Connect { } }

// in view
html"<main>${p.wallet.view(mut link)}</main>"

// in on
if p.wallet.on(mut link, event) { return }
```

![The wallet list, the code for a phone, and the account panel](docs/connect.png)

Run it with `blood run connect.main`. Phones, a network picker, ENS names, the balance and sign-in are settings. It comes in light, dark or your own colors and font. All of it is in [the guide](docs/connect.md).

## Tokens and chains

```blood
let base = blood3.base("https://your-rpc.example")
let usdc = blood3.erc20(address)

if link.token(usdc) is .Some(t) {
    let words = t.show(link.get(usdc.balance_of(me)) ?? uint.U256.ZERO)      // 1.5 USDC
    if t.parse(typed) is .Some(amount) { link.send(usdc.transfer(to, amount)) }
}
```

No ABI file? One line of Solidity is enough:

```blood
let price = blood3.written("function price() view returns (uint256)")?
if link.call(store, price, []) is .Some(v) { let wei = blood3.as_u256(v[0])? }
```

[Tokens, chains and contracts from text](docs/tokens.md) has every network and function.

## Typed contracts

Point the command at an ABI from Foundry or Hardhat, or at a bare ABI file:

```sh
blood run binder.main -- contracts/out/Shop.sol/Shop.json yours.shop examples/yours/shop/shop.blood
```

Then call the contract by name:

```blood
let store = shop.at(blood3.Address.parse("0x...") ?? blood3.ZERO_ADDRESS)

link.get(store.stock(item))              // Option<uint.U256>
link.send(store.rename(item, "Mug"))     // a transaction
link.send(store.buy(item).paying(wei))   // only payable functions have .paying
store.bought_events(logs)                // Vec<Bought>
shop.reason(data)                        // the contract's own errors, as an enum
```

| Solidity | Blood |
| --- | --- |
| `uint8` to `uint64` | `u64` |
| Larger `uint` | `uint.U256` |
| `int` of any size | `blood3.Signed` |
| `address` | `blood3.Address` |
| `bool`, `string` | `bool`, `str` |
| `bytes`, `bytes32` | `Vec<u8>` |
| Arrays, structs | `Vec`, a named struct |
| `maxPerWallet` | `max_per_wallet` |

Overloads get a number: `pair`, `pair_2`. A value too big for its type is refused before anything is sent.

## The link

Your page gets a `Link` in `view` and `on`.

| | |
| --- | --- |
| `get(read)`, `balance(address)`, `file(name)` | An answer, or `None` until it arrives |
| `past(search, since)` | Events that already happened, and new ones |
| `name_of(address, chain)`, `address_of(name, chain)` | ENS |
| `fee(write)` | About what the network will charge |
| `reads()` | `Loading`, `Ready`, `Unreachable` or `WrongContract` |
| `retry()` | Ask everything again |
| `wallets()`, `connect(id)`, `disconnect()` | |
| `account()`, `on_right_chain()`, `switch_chain()` | |
| `pairing()`, `phone_app()`, `cancel()` | Connecting a wallet on a phone |
| `chain()`, `use_chain(chain)` | The network the page is on, and moving it to another |
| `get_on`, `balance_on`, `past_on` | The same questions, to another network |
| `send(write)` | Rehearse, open the wallet, wait for the network |
| `start(write, label)`, `jobs()` | The same, [several at once](docs/reads.md#several-transactions-at-once) |
| `token(t)`, `supports(at, id)`, `call(at, written, values)` | [Tokens, and contracts without an ABI](docs/tokens.md) |
| `tx()` | `None`, `Checking`, `Signing`, `Sent` or `Done` with its events |
| `sign(text)`, `sign_in(...)`, `sign_typed(...)` | Ask for a signature. Free, and nothing is sent |
| `signature()` | `None`, `Waiting`, or `Done` with who signed, what, and the bytes |
| `failure()`, `why()` | What went wrong, as a value or in words |
| `clear()` | Put a finished transaction or signature away |
| `time()` | The visitor's clock, in seconds |

In your HTML, these attributes call `on`:

| | |
| --- | --- |
| `data-on="buy"` `data-value="3"` | When it's clicked |
| `data-input="amount"` | When someone types, with the text |
| `data-key="ArrowRight"` | On an element with `data-on`, also when that key is pressed |
| `data-forget` | On a disconnect button, so the wallet isn't offered again on the next visit |

`html"..."` is Blood's own. It escapes everything you put in it, so a token or wallet name can't become markup.

## Past events

The ABI command makes a search for every event. Pass `.None` for a value that can be anything:

```blood
let sales = link.past(store.bought_search(.None, .Some(me)), .Block { n: 19_000_000 })

html.each(sales.found, { s => html"<li>${s.event.item} in block ${"${s.block}"}</li>" })
```

Start from the block the contract was deployed in, or use `.Last { blocks: 5000 }`. `found` fills up as it searches, oldest first, and `complete` is true once it has caught up. RPCs limit how many blocks they'll search at once, so Blood3 asks in stretches and shrinks them when it's refused. A short range is still much faster.

## Phone wallets

Get a free project ID from [dashboard.walletconnect.com](https://dashboard.walletconnect.com) and allow only your own domain there. Then add this to your page:

```blood
fn walletconnect(p: Shop) -> Option<blood3.WalletConnect> {
    .Some(blood3.WalletConnect { project: "your project ID", name: "Shop" })
}
```

and `allow: [blood3.RELAY]` to your site. WalletConnect joins the list in `link.wallets()`. While it's connecting, show the code:

```blood
if link.pairing() is .Some(phone) {
    phone.picture()                                     // a QR code
    html.each(phone.apps(), { a => a.anchor() })        // links, for someone already on their phone
}
```

Tell people to scan that code with the scanner inside their wallet app. A phone's own camera opens whichever app claimed WalletConnect links first. For the camera, show `a.picture()` instead, a code that opens one particular app.

After that, everything works as it does with a browser wallet. When something needs confirming, `link.phone_app()` gives you a link to the wallet's app. The connection survives a refresh, and its keys stay in the visitor's browser. Pages that don't use WalletConnect don't carry its code.

## Deploying a contract

If the ABI has a constructor, the typed contract gets a `deploy` function. Put the compiled code next to your page as an asset and send it like anything else:

```blood
if link.file("Shop.bin") is .Some(code) {
    link.send(shop.deploy(blood3.unhex(code.trim()) ?? [], "My shop", owner))
}

// Once it's done:
if link.created() is .Some(c) { html"<p>It's at ${"${c.at}"}, from block ${c.block}.</p>" }
```

`forge inspect Shop bytecode > Shop.bin` makes that file. [BloodMint's owner page](https://github.com/sp0oby/BLOODMINT/tree/main/owner) works this way.

## Names, fees and other chains

```blood
link.name_of(account, mainnet)           // Some("vitalik.eth"), only if the name points back
link.address_of("vitalik.eth", mainnet)  // Looking, Found or Missing

link.fee(store.buy(item).paying(wei))    // in wei, on top of the price
store.rename(item, "Mug").gas(90_000)    // your own gas limit
store.rename(item, "Mug").fees(most, tip)

link.get_on(base, store.stock(item))     // read from another network
link.use_chain(base)                     // move the whole page there
```

`mainnet` and `base` are `blood3.Chain` values. List any chain besides your main one in the site's `chains`, so the page is allowed to contact it. Names go through ENS's Universal Resolver, which covers ENSv2. Wallets pick good fees by themselves, so only set them if you have a reason.

## Signing

**Sign in with Ethereum.** Blood3 writes the standard message, with your site's real address in it:

```blood
link.sign_in(blood3.SignIn { nonce, statement: "Sign in to see your drops.", lasts: 600 })
```

Then send `text` and `bytes` from `signature()` to your server. The page can't decide who is signed in, so your server has to check four things: the signature matches the address, the nonce is one it just gave out, the site is yours, and it hasn't expired. Most languages have a library for this. In Blood, `blood3.node` [does all four](docs/scripts.md#check-who-signed). [`examples/signin`](examples/signin/signin.blood) is the page side.

**Approve a token without a transaction.** For tokens with `permit` (EIP-2612):

```blood
link.sign_typed(blood3.permit(token, "Coin", "1", chain_id, owner, spender, amount, nonce, deadline))

// later, from anyone's wallet
if blood3.split_signature(bytes) is .Some(p) {
    link.send(coin.permit(owner, spender, amount, uint.U256.from_u64(deadline), p.v, p.r, p.s))
}
```

`nonce` comes from the token's `nonces(owner)`. Treat a signed permit like a payment: whoever holds it can use it.

**Anything else typed.** Build a `blood3.Typed` with a `Domain`, its `Shape`s and a message. Nested structs and lists work, and values that don't fit are refused before the wallet opens.

## NFT art

```blood
if link.get(nft.token_uri(id)) is .Some(uri) && link.piece(uri, "https://ipfs.io") is .Some(piece) {
    html"<figure>${piece.picture()}<figcaption>${piece.name}</figcaption></figure>"
}
```

`piece.traits` is a list of `kind` and `value`. `piece.show()` plays a video or sound instead of showing its still picture, and `piece.media()` says which kind it is. For ERC-1155, `link.piece_of(uri, id, gateways)` puts the token's number where the address says `{id}`. The page may only load from places you name, so add the gateway to your site: `allow: ["https://ipfs.io"]`. Public gateways can be slow or turn visitors away, so `link.piece_from(uri, [...])` takes a list and moves on when one fails.

Metadata and wallet logos come from strangers. Blood3 shows both as inert pictures, and `wallet.logo()` is `None` when a wallet doesn't send a usable one.

### Any chain

```blood
blood3.ethereum("https://your-rpc.example")
blood3.chain_by_id(8453, "https://your-rpc.example")          // one of the 40 it knows
blood3.Chain { id: 31337, name: "Mine", rpc: "http://127.0.0.1:8545", symbol: "ETH" }.with_multicall()

blood3.ethereum("https://your-rpc.example").backed_by(["https://another.example", "https://a-third.example"])
```

Blood3 uses the first RPC until it stops answering, answers with something that isn't JSON-RPC, or says to slow down. Then it asks the next one the same question and stays there. A contract refusing something isn't an outage, so that doesn't switch.

### Testing a page

Write `pretend` on your page to answer in place of a chain and a wallet, then:

```blood
let s = blood3.stage(Shop.new(), chain())
s.press("connect", "pretend")
s.wait()
assert s.html().contains("0x7099...79C8")
```

[BloodMint](https://github.com/sp0oby/BLOODMINT) tests a whole mint this way.

## Scripts and servers

`blood3.node` asks a chain the same questions from a program. Every holder of a collection, in a file:

```sh
blood run collection.holders.main -- RPC CHAIN_ID CONTRACT FIRST_BLOCK owners.csv
```

```blood
let node = blood3.node.Node.new(chain)
node.get(shop.price())?
node.past(nft.transfer_search(.None, .None, .None), .Block { n: 19_000_000 })?
```

It also follows new events through reorganisations, prepares and sends transactions, and checks who signed, contract wallets included. [The guide](docs/scripts.md) covers all of it.

**Signing with a key.** `blood3.signer` opens an encrypted keystore and signs transactions, messages and typed data. You have to say how much it may spend. Read [Keys](docs/keys.md) first: it's for testnets and small bot wallets, not for savings or deployer keys.

## Security

No professional has audited Blood3. Automated auditors that hadn't written the code tried to break it before `0.6.0`. They found one serious problem and thirteen smaller ones, and all are fixed. [Security](docs/security.md) lists them, says what to trust it with today, and what nobody has checked yet.

## What's where

| | |
| --- | --- |
| `lib/` | The library: addresses, amounts, ABI, allowlists, the link and pages |
| `kit/` | Builds and serves the site. `host.blood` holds the one script |
| `binder/` | The command that turns an ABI into Blood |
| `connect/` | The connect button |
| `node/` | The client for scripts and servers |
| `curve/`, `signer/` | Signature math, and signing with a key |
| `docs/` | The guides |
| `examples/tip/` | A page in one file |
| `examples/signin/` | Sign in with Ethereum |
| `examples/connect/` | Nothing but the connect button |
| `examples/collection/` | Two scripts: holders to a file, and mints as they happen |
| `examples/pay/` | Sends coins from a keystore, on a local chain |
| `zoo/` | A contract full of awkward types, for the tests |

Run the tests with `blood test`. They compare Blood3's encoding with Foundry's `cast`, decode answers, events and errors recorded from a local chain, and compare signed messages and ENS lookups with viem.

## Limits

- **Transactions that depend on each other**, such as `approve` and then a deposit, have to wait for one another. The list of transactions isn't kept when the page is reloaded.
- **WalletConnect** has connected a real phone through their own relay, and is tested against an older release of their wallet library. Try it with the wallets your people use before you launch. Wallets may say they can't verify your site, because Blood3 doesn't use WalletConnect's Verify service.
- **ENS names** have to be plain letters, digits, `-` and `_`. Names with other characters, or records kept off chain, show as the address.
- **The page trusts your RPCs** for what it shows. Its address is visible to visitors, so restrict the key to your domain.
- **Scripts use Blood's own https**, which nobody has audited. Pages use the browser's.
- **Size.** The tip jar is about 240 KB of WebAssembly, 100 KB compressed. The connect button adds about 40 KB compressed.

## Help wanted

Everything here can be built on. These would help most, roughly in this order:

1. **A review by a cryptographer** of `curve/` and `signer/`. They're about 1,500 lines, and well tested.
2. Smart accounts and sponsored gas: ERC-4337, EIP-5792 and EIP-7702.
3. WebSocket subscriptions, in pages and in scripts.
4. Tries with real wallets and phones, and in Firefox and Safari. Tell us what broke.
5. Scripts and keys on Mac, Windows and ARM.
6. Rollup extras: bridging, and the data fee on OP Stack chains.
7. Smaller pages, and ENS names with other alphabets.

Open an issue before anything large. Code that encodes, hashes or signs needs a test against an outside tool such as `cast` or viem. [`AGENTS.md`](AGENTS.md) has the rules, for people and their agents.

## Credits

Blood3 contains no code copied from other Blood projects. It's built with and shaped by these:

- **[Blood](https://github.com/anomalyco/blood)** by Anomaly (MIT). Blood3 depends on its `html`, `http` and `uint` packages.
- **[viem](https://viem.sh), [wagmi](https://wagmi.sh) and [TypeChain](https://github.com/dethcrypto/TypeChain)**, for the ideas behind typed contracts and self-refreshing reads.
- **[OpenZeppelin](https://github.com/OpenZeppelin/openzeppelin-contracts)**, whose Merkle proof format the allowlists follow.
- **[Foundry](https://getfoundry.sh)** and viem, which made the test data.
- The wordmark is drawn from [DM Sans](https://github.com/googlefonts/dm-fonts) (SIL Open Font License).
- **[RainbowKit](https://rainbowkit.com)**, [ConnectKit](https://docs.family.co/connectkit) and [AppKit](https://reown.com/appkit), for what a connect button should do.
- **[noble-curves](https://github.com/paulmillr/noble-curves)** and [Wycheproof](https://github.com/C2SP/wycheproof), which the signatures are tested against. The curve uses the complete addition formulas of Renes, Costello and Batina.
- **[Multicall3](https://github.com/mds1/multicall3)**, which the grouped reads go through.

Also worth a look: [triblood](https://github.com/Danijel-Enoch/triblood), an ethers-style library for Blood that handles keys and signing, for programs rather than web pages.

## Changelog

**0.6.0**

- A connect button, `blood3.connect`, with phones, networks, ENS names, balance and sign-in.
- Reads go out together through Multicall3.
- Several transactions at once with `Link.start`, and pages follow one that's sped up or cancelled.
- ERC-20, ERC-721 and ERC-1155 without an ABI, 38 more networks by name, and contracts from a line of Solidity.
- `blood3.node` for scripts and servers: read, watch, prepare, send, and check sign-ins, contract wallets included.
- `blood3.curve` and `blood3.signer`: signatures in plain Blood, and signing with a key from a keystore.
- Packed encoding, `create` and `create2` addresses, and gwei.
- **Security:** an ABI file could write its own code into the contract file made from it. Update before you use an ABI from someone else. Fourteen findings in all, in [Security](docs/security.md).
- Fixed: in Chrome, a request that timed out didn't move on to the backup RPC.

**0.5.0**

- Pages can deploy contracts: a generated `deploy` function, and `Link.created` for the new address and block.
- `Site.out` and `kit.Folder` build and serve a site from another folder, so a project can have two.

**0.4.1**

- Fixed: a picture address with accents or emoji near the start could stop the page.
- Fixed: an RPC reporting an impossible block number could stop the page.
- New tests feed damaged messages from wallets, RPCs, phones and token metadata to the library.
- The repo now names the Blood version it needs, so a newer Blood still builds it.

**0.4.0**

- Backup RPCs with `Chain.backed_by`.
- ERC-1155 art with `Link.piece_of` and `fill_id`.
- Video and sound with `Piece.show`, and `Piece.media` for what kind a piece is.

**0.3.3**

- Once one IPFS gateway has delivered, the others aren't asked again.
- `AGENTS.md`, for coding agents.

**0.3.2**

- `Link.piece_from` tries several IPFS gateways in turn.

**0.3.1**

- `App.picture`, a code that opens one particular wallet app from a phone's camera.

**0.3.0**

- Past events with `Link.past`, and a generated search for every event. Make your typed contracts again to get them.
- WalletConnect, with a QR code and links for phones.
- ENS names, network fees, gas settings, and reading from several chains.
- A transaction that's sped up or cancelled in the wallet no longer leaves the page waiting.
- Smaller pages.

**0.2.1**

- NFT names, pictures and traits with `Link.piece`.
- Wallet logos show up. They were blocked before.

**0.2.0**

- Messages, Sign in with Ethereum, and typed data such as token permits.

**0.1.0**

- First release: typed contracts from an ABI, reads, transactions, browser wallets and pages.

## License

[MIT](LICENSE). Not affiliated with Anomaly.
