<div align="center">

<img alt="Blood3" src="docs/blood3.svg" width="440">

**web3, but [Blood](https://github.com/anomalyco/blood). Typed contracts, browser wallets, and the page itself.**

[Quick start](#quick-start) · [Make your own](#make-your-own) · [Typed contracts](#typed-contracts) · [The link](#the-link) · [Signing](#signing) · [Limits](#limits) · [Credits](#credits)

</div>

> [!WARNING]
> **Blood3 is early (`0.2.1`) and will change, with no backward compatibility before `1.0`.**
> It targets Blood `0.0.30`, which is pre-alpha. It isn't audited. Try everything on a testnet first.

Blood3 does for Blood what viem and wagmi do for TypeScript. You write one Blood file, and it compiles to a static site that talks to any EVM chain.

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
- **Reads that look after themselves.** Ask for a value where you show it. Blood3 batches the questions, remembers the answers and refreshes them.
- **A rehearsal before every transaction.** It runs against the chain first. If it would fail, the wallet never opens and you get the contract's own error.
- **Signing.** Messages, Sign in with Ethereum, and typed data such as gasless token approvals.
- **NFTs.** Turn a `tokenURI` into a name, a picture and traits, from IPFS, the web or fully on chain.
- **Any browser wallet.** It finds wallets through EIP-6963 and can switch or add the network.
- **The page in Blood.** You write no JavaScript files. Blood3 brings one script of about 120 lines, because browsers only let JavaScript talk to wallets.
- **Tests without a browser.** Give a page pretend answers and press its buttons from a Blood test.
- **No keys.** The wallet does all the signing.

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
Read README.md and examples/tip/tip.blood in this repo. Copy the example to examples/yours and turn it
into a page for my contract. Its ABI is in PATH. Make the typed contract with binder.main first,
and check your work with `blood check` and `blood test`.
```

<details>
<summary><b>Use it from another repo</b></summary>

Put this in your `package.blood`, along with the `entry` and `ffi` lines from [`examples/tip/package.blood`](examples/tip/package.blood), and run `blood pkg lock`. To use your fork instead, change the address and the commit:

```blood
deps: [
    Dep { name: "blood3", source: .Git { url: "https://github.com/sp0oby/BLOOD3.git", rev: "ceac5da9a2bacf3a4dc544668882ef88b3fe7368", path: "lib" } },
    Dep { name: "blood3.kit", source: .Git { url: "https://github.com/sp0oby/BLOOD3.git", rev: "ceac5da9a2bacf3a4dc544668882ef88b3fe7368", path: "kit" }, caps: [.Clock, .Fs, .Net, .Process, .Random, .Scheduler, .Stdio] },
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
| `reads()` | `Loading`, `Ready`, `Unreachable` or `WrongContract` |
| `retry()` | Ask everything again |
| `wallets()`, `connect(id)`, `disconnect()` | |
| `account()`, `on_right_chain()`, `switch_chain()` | |
| `send(write)` | Rehearse, open the wallet, wait for the network |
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

## Signing

**Sign in with Ethereum.** Blood3 writes the standard message, with your site's real address in it:

```blood
link.sign_in(blood3.SignIn { nonce, statement: "Sign in to see your drops.", lasts: 600 })
```

Then send `text` and `bytes` from `signature()` to your server. The page can't decide who is signed in, so your server has to check four things: the signature matches the address, the nonce is one it just gave out, the site is yours, and it hasn't expired. Most languages have a library for this. In Blood, `blood3.message_digest(text)` gives the hash, and Blood's `secp256k1` package recovers the signer. [`examples/signin`](examples/signin/signin.blood) is the page side.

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

`piece.traits` is a list of `kind` and `value`. The page may only load from places you name, so add the gateway to your site: `allow: ["https://ipfs.io"]`.

Metadata and wallet logos come from strangers. Blood3 shows both as inert pictures, and `wallet.logo()` is `None` when a wallet doesn't send a usable one.

### Any chain

```blood
blood3.ethereum("https://your-rpc.example")
blood3.Chain { id: 8453, name: "Base", rpc: "https://your-rpc.example", explorer: "https://basescan.org", symbol: "ETH" }
```

### Testing a page

Write `pretend` on your page to answer in place of a chain and a wallet, then:

```blood
let s = blood3.stage(Shop.new(), chain())
s.press("connect", "pretend")
s.wait()
assert s.html().contains("0x7099...79C8")
```

[BloodMint](https://github.com/sp0oby/BLOODMINT) tests a whole mint this way.

## What's where

| | |
| --- | --- |
| `lib/` | The library: addresses, amounts, ABI, allowlists, the link and pages |
| `kit/` | Builds and serves the site. `host.blood` holds the one script |
| `binder/` | The command that turns an ABI into Blood |
| `examples/tip/` | A page in one file |
| `examples/signin/` | Sign in with Ethereum |
| `zoo/` | A contract full of awkward types, for the tests |

Run the tests with `blood test`. They compare Blood3's encoding with Foundry's `cast`, decode answers, events and errors recorded from a local chain, and compare signed messages with viem.

## Limits

- **No WalletConnect.** On a phone, people open the page in their wallet app's own browser.
- **Not built yet:** past events, ENS names and fee controls.
- **One chain and one open transaction** per page. It doesn't follow a transaction you speed up in your wallet.
- **The page trusts your RPC** for what it shows. Its address is visible to visitors, so restrict the key to your domain.
- **Size.** The tip jar is about 200 KB of WebAssembly before compression.

## Credits

Blood3 contains no code copied from other Blood projects. It's built with and shaped by these:

- **[Blood](https://github.com/anomalyco/blood)** by Anomaly (MIT). Blood3 depends on its `html`, `http` and `uint` packages.
- **[viem](https://viem.sh), [wagmi](https://wagmi.sh) and [TypeChain](https://github.com/dethcrypto/TypeChain)**, for the ideas behind typed contracts and self-refreshing reads.
- **[OpenZeppelin](https://github.com/OpenZeppelin/openzeppelin-contracts)**, whose Merkle proof format the allowlists follow.
- **[Foundry](https://getfoundry.sh)** and viem, which made the test data.
- The wordmark is drawn from [DM Sans](https://github.com/googlefonts/dm-fonts) (SIL Open Font License).

Also worth a look: [triblood](https://github.com/Danijel-Enoch/triblood), an ethers-style library for Blood that handles keys and signing, for programs rather than web pages.

## License

[MIT](LICENSE). Not affiliated with Anomaly.
