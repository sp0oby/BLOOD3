# Signing with a local key

Two packages and an example. All of it is plain Blood. There is nothing to install on Linux, Mac or Windows: no C library, no FFI, no grants.

| Folder | Namespace | What it does |
| --- | --- | --- |
| `curve/` | `blood3.curve` | secp256k1: recover who signed, check signatures, and sign. |
| `signer/` | `blood3.signer` | Opens a key, signs messages, typed data and transactions. Optional: nothing else in Blood3 needs it. |
| `examples/pay/` | `pay` | A command-line program that sends coins from a keystore. |

## Should you use it?

**Yes, for:** testnets, local development, and small bot wallets that hold only what you could lose without minding much.

**No, for:** treasuries, a deployer key that owns contracts or holds money, or your own savings. Use a hardware wallet, or a browser wallet through a Blood3 page.

No professional has audited this. See [Security](security.md) for the review it has had. The language is pre-alpha, and so is its compiler. The signatures are checked against other tools in tens of thousands of cases, but that shows they are right, not that the key is safe.

## Threat model

What it protects against:

- **A stolen keystore file.** The key is encrypted with your password. A weak password can still be guessed.
- **A key left in shell history, `ps`, logs or error messages.** There is no way to pass one as an argument. Errors never carry a key, a password or even a file's name, because people paste keys where paths should go.
- **A key printed, copied, compared or saved by accident.** Blood refuses to compile a program that does any of it, or that forgets to close the key.
- **Key files others can read.** They are refused. The check is on the file it has open, so it can't be swapped in between.
- **A hostile keystore file.** Absurd scrypt and pbkdf2 settings are refused before any work is done.
- **Common mistakes.** A missing recipient, the wrong chain, a tip above the fee, and amounts or fees over the limits you set.
- **A faulty signature, which could give the key away.** Every signature is checked against the key before it is returned. Every transaction is read back and compared too.
- **Simple timing attacks.** Signing takes the same steps whatever the key is. See below for how far that was tested.
- **A key ending up in a web page.** It doesn't compile to WebAssembly.

What it does **not** protect against:

- **Malware, or anyone who can act as you or as root.** They can read the program's memory, swap the program, or record what you type.
- **Memory being written to disk.** The key's memory isn't locked, so it can reach swap or a hibernation file. If the program crashes, a core dump can hold the key. Run `ulimit -c 0` first and use encrypted swap.
- **Crashes and kills.** The key is wiped by `close`. A trap, `kill -9` or a power cut skips that.
- **Copies the compiler makes.** Registers and the stack are wiped only as far as Blood allows. A search of a running program's memory found one copy of the key while it was open and none after `close`, in a release and a dev build on one Linux machine.
- **Power, radio, cache and fault attacks, and other programs on the same processor core.** Nobody has tested for these.
- **Signing something you didn't mean to.** `summary` shows what a transaction is, not what a contract will do with it. A token permit is only typed data, but it can hand over every token you have.
- **A node that lies** about the nonce, the gas price or a balance. The limits you have to give stop the worst of it.
- **Blood itself:** its compiler, its scrypt and its SHA-256 are unaudited too.

## Opening a key

Safest first. All of these are `linear`: you must `close` the key, and `defer key.close()` does that on every ordinary way out.

```blood
// Asks for the password at the terminal, without showing it.
let key = blood3.signer.open_keystore("keys/bot")?
defer key.close()
```

| Function | Where the key comes from |
| --- | --- |
| `open_keystore(path, expect)` | An encrypted keystore. The password is typed. |
| `open_keystore_with(path, password_path, expect)` | The same. The password is the first line of a file only you can read. |
| `open_key_file(path)` | 64 hex digits in a file only you can read (`chmod 600`). |
| `open_key_env(name)` | An environment variable. **The weakest**: for build servers with nothing better. Your other programs can read it, every program you start gets a copy, and it can't be wiped. |
| `unlock(json, password, expect)`, `take_key(mut bytes)` | Bytes you already have. `take_key` wipes them. |

`expect` is the address you think it is, such as `.Some(mine)`. Give it. cast writes no address in its files, so without it a damaged file can open as an account nobody knows, and coins sent there are gone.

Make a keystore with `cast wallet import NAME --interactive`. Files from geth and ethers work too. Version 3 only, `aes-128-ctr`, with scrypt or pbkdf2.

## Signing

```blood
let text = blood3.signer.sign_message(key, "hello")?          // EIP-191, 65 bytes
let permit = blood3.signer.sign_typed(key, typed)?            // EIP-712, from a blood3.Typed
```

```blood
let fee = blood3.signer.Fee.Market { most: gwei(30), tip: gwei(1) }
let t = blood3.signer.tx_from(blood3.transfer(to, amount), 31337, nonce, 21000, fee)?
let limits = blood3.signer.at_most("1", "0.01")?              // coins sent, and gas at most
std.sys.Stdio.eprintln(t.summary())
let signed = blood3.signer.sign_tx(key, t, limits)?
let raw = signed.raw_for(chain_the_node_is_on)?               // refuses if it isn't 31337
```

`summary` gives one line such as `Chain 31337: send 1.5 coins to 0x7099... (gas at most 0.000084 coins, nonce 0)`, with the whole address.

- **Limits have no default.** You have to say the most this program may send and the most it may pay for gas, per transaction. They don't add up over time: a program that runs by itself needs its own daily count.
- **Base, Optimism and other OP Stack chains take a data fee on top of the gas.** Nothing in a transaction can cap it, so it isn't in the limit or in the summary.

- `Fee.Market` is EIP-1559, `Fee.Fixed` is EIP-2930 and `Fee.Legacy` is the oldest kind, with EIP-155.
- `tx_from` takes anything that makes a `blood3.Write`: generated contract functions, `blood3.transfer` and `blood3.create`.
- For a deployment, set `creates: true`. Without it, a transaction with no recipient is refused. So is one to the zero address, which is what a missing one usually looks like.
- `Signed` has `from`, `hash`, `chain` and `summary`. The bytes only come out of `raw_for`, which wants the node's answer to `eth_chainId`.
- `read_tx(raw)` reads a signed transaction back, strictly, and says who really signed it.

## Checking signatures, for servers

`blood3.curve` also works in WebAssembly, except for the parts that take a secret.

```blood
// r and s are 32 bytes each. recovery is v - 27. None if anything is off, and it never traps.
let who = blood3.curve.signer_of(digest, r, s, recovery)
```

There is also `recover`, `verify`, `address_of` and `is_public_key`. A high `s` is refused unless you pass `true` at the end, because Ethereum refuses it in transactions.

## With the scripts client

[`node.prepare`](scripts.md#send) fills in the nonce, the gas and the fee. This turns its answer into something to sign, then sends it:

```blood
let u = node.prepare(shop.buy(item).paying(wei), key.address())?
let t = blood3.signer.Tx { chain: u.chain_id, nonce: u.nonce, gas: u.gas, fee: .Market { most: u.max_fee, tip: u.tip }, to: u.to, creates: u.to is .None, value: u.value, data: u.data.clone() }
let signed = blood3.signer.sign_tx(key, t, blood3.signer.at_most("1", "0.01")?)?
let hash = node.send_raw(signed.raw_for(u.chain_id)?)?
```

## How it was made, and what was tested

- **The curve.** 64-bit limbs, and the complete addition formulas of Renes, Costello and Batina, so no pair of points is a special case. `k * G` reads whole tables and does the same 64 additions every time. It is split in two with a number that differs for every key and run. The nonce is RFC 6979's.
- **Written here:** the curve, AES-128 in counter mode, RLP and the keystore reader. **From Blood's std:** scrypt, pbkdf2, HMAC, SHA-256, Keccak, constant-time comparison, `Secret`, and the password prompt. std's AES is private except for AES-GCM, which can't start from a keystore's counter.
- **Arithmetic against Python integers:** about 78,000 cases of field, scalar, point and recovery arithmetic in two runs, none wrong. Another 1,140 were Wycheproof signatures.
- **Signatures against noble-curves:** 18,000 random keys and hashes, byte for byte, none wrong.
- **Transactions, messages and typed data:** 4,800 of each against viem, and about 1,800 in all against `cast`, byte for byte, none wrong. They include halves with leading zeros, zero amounts, empty data, 70,000 bytes of data and access lists.
- **Keystores** made by cast, ethers and eth-keyfile open. So does the pbkdf2 example that comes with the format.
- **Fuzzing:** 200,000 damaged transactions and 6,000 damaged keystores. None crashed it or was taken for the original. The most memory used was 344 MB, for a whole run.
- **On anvil:** a transfer, a deployment and a contract call, in each of the three kinds.
- **Branches:** in the x86-64 machine code, release and dev, every conditional jump in the secret paths is a loop counter, a bounds check on a public index, a check of the processor, or a check whose answer is public. ARM code was not looked at.
- **Timing:** a fixed secret against random ones, 58,000 runs each, two times, on a busy two-core machine. A t above 4.5 would point to a leak. This is a simple test, not a proof.

| | Typical time | Largest t |
| --- | --- | --- |
| `k * G` | 14 us | 1.5 |
| 1/k | 10 us | 1.4 |
| public key | 32 us | 1.5 |
| sign | 113 to 128 us | 1.8 |
| a function that does leak, to show the test works | 53 us | 940 |

Speed on that machine, release build: sign 118 to 147 us, recover 80 to 92 us, verify 71 to 86 us. With other programs busy, up to 60% more. A dev build is about 20 times slower.

## Known limits

- The password prompt needs a real terminal. Ctrl+C there counts as no password.
- Keystores with scrypt settings that RFC 7914 rules out (`r` of 1 with `n` of 65,536 or more) are refused. One of the two examples in the format's own documents is like that. `cast` refuses them too.
- ethers changes passwords with unusual letters to a standard form (NFKC) first. This doesn't, so type such a password the way ethers stored it.
- On Windows, files with a bare key or a password are refused, because who can read them can't be checked. Typing the password should work there, but nothing here was run on Windows or a Mac.
- macOS access lists aren't checked, only the ordinary permissions. A file's owner isn't checked either.
- No blob transactions, and no EIP-7702. An EIP-7702 authorization hands over the whole account, so it was left out.
- No recovery phrases, and no way to make or save a key. Use `cast wallet new`.
- The error for WebAssembly is a division by zero in a constant named `A_WEB_PAGE_MUST_NEVER_HOLD_A_PRIVATE_KEY`. Blood has no nicer way to refuse a target.

## Credits for the README

- The steps for 1/x and the square root, and the idea of splitting `k * G`, follow [libsecp256k1](https://github.com/bitcoin-core/secp256k1) (MIT).
- The limb arithmetic follows the Ed25519 and P-256 code in [Blood](https://github.com/anomalyco/blood) (MIT).
- Behavior and test vectors come from [viem](https://github.com/wevm/viem) and [noble-curves](https://github.com/paulmillr/noble-curves) (both MIT). No code was copied.
- `curve/vectors.blood` holds test cases from [Wycheproof](https://github.com/C2SP/wycheproof) (Apache-2.0).
