# Security

**No professional has audited Blood3.** Before `0.6.0`, each part was reviewed by automated auditors that hadn't written it. They tried to break it and proved what they found with tests. That finds real mistakes, but it isn't what a security firm does, and it can't promise there are no others. Blood itself is pre-alpha too.

Found a problem that could cost someone money? Open an issue that says so, without the details, and ask for a private way to send them.

## What the review found

All of these are fixed, and tests keep them that way. The data fee can't be capped, so there the fix was to say so.

| Where | What | How bad |
| --- | --- | --- |
| Typed contracts | An ABI file could write its own code into the contract file made from it. This was in `0.5.0` and earlier | High |
| Grouped reads | One contract could change another's answer. Groups now ask one contract, unless you choose otherwise | Medium |
| ABI | A small answer could take gigabytes of memory | Medium |
| Tokens | A token that answers `false` looked like a success | Medium |
| Wallets | A wallet using another's name hid the real one. Both show now | Low |
| Wallets | An extension could pass for the phone wallet and change the address shown | Low |
| WalletConnect | The relay could play back an old change of account | Low |
| Past events | A page believed events it hadn't asked for | Low |
| Transactions | After an odd answer from a wallet, the page said to try again, which could pay twice | Low |
| Scripts | An RPC could suggest a very large tip | Low |
| Keys | The fee limit looked complete on Base and Optimism, which add a data fee | Low |
| Keys | Misleading typed data could be signed | Low |
| Keys | A damaged keystore could open as another account. Pass `expect` to be sure | Low |
| `examples/pay` | It printed whatever hash the node gave it | Low |

## What to trust it with

| | |
| --- | --- |
| Pages where people use their own wallet | The wallet shows what's being signed, and holds the key. Try yours on a testnet first |
| Scripts that only read | Fine, as long as a wrong answer from an RPC isn't expensive |
| Scripts with a key | Testnets, and small bot wallets you could afford to lose. Linux on x86-64 is the only system tested |
| Treasuries, deployer keys, savings | No. Use a hardware wallet |
| A server that logs people in | Use your own node or a local proxy for https. See [Scripts](scripts.md#limits) |

## What nobody has checked

- Real wallets, real phones and public RPCs, beyond a few tries by hand.
- Firefox, Safari and screen readers.
- Scripts and keys on Mac, Windows or ARM.
- Cache, power and other physical attacks on signing.
- Blood's compiler, and its own https, scrypt and SHA-256.
