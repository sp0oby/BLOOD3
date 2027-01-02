# Working with Blood3

Blood3 lets a Blood program read and write contracts from a web page, through the visitor's own wallet. You may be here to build a page with it, or to change the library itself.

## Before you start

1. Load the language first: read `~/.blood/toolchains/*/share/skill/SKILL.md`. Blood is new, so don't guess its syntax. If Blood says version `0.0.30` isn't installed, run `blood toolchain install 0.0.30`.
2. Read `README.md`, then `examples/tip/tip.blood`. It's a whole page in one file.
3. To see everything in use, read `page.blood` in [BloodMint](https://github.com/sp0oby/BLOODMINT).

## Building a page

1. Copy `examples/tip` and rename it, as the README's "Make your own" says.
2. Make typed contracts from the ABI: `blood run binder.main -- ABI.json your.name path/to/file.blood`. Never edit the file it writes.
3. A page is `view` and `on`. `view` runs after every change, so it should only read and draw. Put actions in `on`.
4. Answers arrive later. `link.get(...)` is `None` until they do, so always say what to show meanwhile.
5. After `link.send(...)`, follow `link.tx()` and show `link.why()` when something goes wrong.
6. Write `pretend` so the page can be tried and tested without a chain. `demo.blood` in BloodMint is a full example.

| To | Use |
| --- | --- |
| Connect a wallet | `blood3.connect`, one field and two calls. See `docs/connect.md` |
| Use a token | `blood3.erc20`, `erc721`, `erc1155`. See `docs/tokens.md` |
| Pick a chain | `blood3.base(rpc)` and others, or `blood3.chain_by_id` |
| Send several | `link.start`, `link.jobs`. See `docs/reads.md` |
| Read | `link.get`, `link.balance`, `link.past` |
| Write | `link.send(contract.function(...))`, with `.paying(wei)` if it's payable |
| Deploy | `link.send(contract_file.deploy(code, ...))`, then `link.created` |
| Sign | `link.sign`, `link.sign_in`, `link.sign_typed` |
| Connect by hand | `link.wallets`, `link.connect`, `link.on_right_chain`, `link.switch_chain` |
| Phones | `Page.walletconnect`, `link.pairing`, `link.phone_app` |
| NFT art | `link.piece_from`, or `link.piece_of` for ERC-1155. `piece.show()` plays video |
| Stay up | `Chain.backed_by` with a second RPC |

## Rules

- Never ask for, store or handle a person's private key or recovery phrase. In a page, the wallet signs everything.
- Only a command-line program may use `blood3.signer`, with a keystore its owner opens. Never read the key or the password yourself, never print them, and set limits that fit the job. Read `docs/keys.md` first.
- Put text into pages with `html"..."`, which escapes it. Names, metadata and wallet logos come from strangers.
- Amounts are `uint.U256` in wei. Turn what people type into wei with `blood3.parse_ether`, never with floating point.
- The page can only contact places the site names: `chain`, `chains` and `allow`. If a request is blocked, add it there. Don't loosen the policy in `kit/kit.blood`.
- Nothing in a page is secret, the RPC address included.
- Don't send a real transaction or deploy anything unless the person asks for exactly that. Use a testnet first.

## Writing a script

Copy `examples/collection`, and read `docs/scripts.md`. Calls wait for their answer and fail with `Trouble`. Test them with `Wire.Pretend`, which stands in for an RPC.

## Changing the library

- `lib/` decides, and `kit/host.blood` only carries messages. Keep logic out of the JavaScript.
- `lib/` has no access to files or the network. Keep it that way.
- Anything that encodes, hashes or signs needs a test against an outside tool such as `cast` or viem. See `lib/sign_tests.blood`.
- The WalletConnect code is in `lib/phone.blood`. Pages that don't use it must not grow.
- Nothing in `curve/` may branch or look something up by a secret. Change it only with tests against an outside library.

## Check your work

```sh
blood check
blood test
blood run tip.main      # then look at http://localhost:4173
```
