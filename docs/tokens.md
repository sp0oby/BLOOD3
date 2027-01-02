# Chains, tokens and contracts from text

All of this is in `blood3` itself. A page that uses none of it doesn't grow.

## Networks

```blood
let c = blood3.robinhood("https://rpc.mainnet.chain.robinhood.com")
let same = blood3.chain_by_id(4663, "https://rpc.mainnet.chain.robinhood.com")
```

`base` `base_sepolia` `arbitrum` `arbitrum_sepolia` `optimism` `optimism_sepolia` `polygon` `polygon_amoy` `robinhood` `robinhood_testnet` `bnb` `bnb_testnet` `avalanche` `avalanche_fuji` `zora` `zora_sepolia` `linea` `linea_sepolia` `blast` `blast_sepolia` `abstract` `abstract_testnet` `ape_chain` `ink` `ink_sepolia` `unichain` `unichain_sepolia` `gnosis` `scroll` `celo` `mantle` `berachain` `monad` `world_chain` `soneium` `shape` `sonic` `hyper_evm`.

Every id, name, coin and explorer comes from the chain definitions in the npm package `viem` 2.58.19, and `lib/chains_tests.blood` is a table printed from it. Both Robinhood networks were also checked against https://docs.robinhood.com/chain/connecting: 4663 and 46630, both paid in ETH.

**Multicall3.** viem says it's at the standard address, `0xca11bde05977b3631167028862be2a173976ca11`, on Ethereum, Sepolia and every network above, except two:

| Network | Where viem says it is |
| --- | --- |
| `abstract` | `0xAa4De41dba0Ca5dCBb288b7cC6b708F3aaC759E7` |
| `abstract_testnet` | `0xF9cda624FBC7e059355ce98a31693d299FACd963` |

On Abstract, reads go out one by one unless you write `.with_multicall("0x...")` with that address in full. Robinhood's own page doesn't mention Multicall3, so for those two networks viem is the only source. If it turns out to be missing anywhere, reads go back to one by one.

## Tokens without an ABI

```blood
let usdc = blood3.erc20(address)
if link.token(usdc) is .Some(t) {
    let holds = link.get(usdc.balance_of(who)) ?? uint.U256.ZERO
    let words = t.show(holds)                    // 1.5 USDC
    if t.parse(typed) is .Some(amount) { link.send(usdc.transfer(to, amount)) }
}

let art = blood3.erc721(address)
let owner = link.get(art.owner_of(id))
let mine = link.past(art.transfer_search(.None, .Some(who), .None), .Last { blocks: 50_000 })

let items = blood3.erc1155(address)
let several = link.get(items.balance_of_batch([who, who], [one, two]))
if link.supports(address, blood3.IS_ERC1155) == .Some(true) { link.send(items.set_approval_for_all(shop, true)) }
```

- `Link.token` gives name, symbol and decimals together. Missing ones don't make `link.reads()` say `Unreachable`. If the token doesn't give its decimals, or gives more than 255, they're `None`, `show` says `1500000 units of BARE`, and `parse` refuses. It never guesses 18.
- Names and symbols can be text or `bytes32`. Hidden characters, characters that reverse text and line breaks are taken out, and long ones are cut: 16 characters for a symbol, 64 for a name. `clean_label` does this for any text.
- `show_short` and `format_short` cut to a few decimal places. They never round up, and show `<0.01` instead of zero.
- USDT's `transfer` and `approve` answer nothing, which is fine. USDT refuses to change an allowance that isn't zero, so approve zero first.
- `Link.supports` asks the way ERC-165 says to, so a contract that says yes to everything counts as no.

## Contracts from a line of text

```blood
const PRICE: str = "function price() view returns (uint256)"
const SOLD: str = "event Sold(address indexed who, string indexed tag, uint256 amount)"

let price = blood3.written(PRICE)?               // fails with BadText { why, line }
if link.call(shop, price, []) is .Some(v) { let wei = blood3.as_u256(v[0])? }

let buy = blood3.written("function buy(uint256 id, string note) payable")?
link.send(buy.pay(shop, [blood3.of_u64(7), blood3.of_text("hi")], wei))

let sold = blood3.written(SOLD)?
let past = link.past_of(shop, sold, [.Some(blood3.of_address(who)), .None], .Last { blocks: 1000 })
for f in past.found { let amount = sold.pick(f.event, "amount") }
```

- `written_all` reads a whole file. Structs can be used by name, and comments, semicolons, `external`, `calldata` and the like are fine.
- Also on `Written`: `signature`, `data`, `read`, `answer`, `write`, `deploy`, `read_log`, `events`, `search`, `reason`, `pick`. `abi_json` turns lines into a JSON ABI.
- Values are made with `of_u64` `of_u256` `of_signed` `of_address` `of_bool` `of_text` `of_bytes` `of_many`, and read with `as_*`.

The binder takes the same text:

```sh
blood run binder.main -- shop.abi shop shop/shop.blood
```

## Small things

```blood
blood3.encode_packed([.Address, .Uint { bits: 96 }], [blood3.of_address(who), blood3.of_u64(5)])?
blood3.hash_packed(kinds, values)?
blood3.keccak(bytes)
blood3.create_address(deployer, nonce)
blood3.create2_address(factory, salt, code)      // None unless salt is 32 bytes
blood3.create2_address_of(factory, salt, code_hash)
blood3.is_checksummed("0x5aAeb6053F3E94C9b9A09f33669435E7Ef1BeAed")
blood3.format_gwei(wei)
blood3.parse_gwei("1.5")
```

Hashes for signed messages and typed data were already there: `message_digest` and `Typed.digest`.

## Limits

- `transfer`, `transfer_from` and `approve` count as refused if the token answers `false` when they're tried. For a generated contract, add `.or_refuse()` to the write. What happens when it's mined can still differ, so look at `transfer_events(logs)` afterwards.
- A token can call itself anything. Know it by its address. Lookalike letters aren't caught.
- `Link.token` and `Link.supports` can't tell a contract that refuses from an RPC that's down. They ask again with every refresh.
- Transfers whose addresses aren't indexed, as in some early NFTs, aren't read.
- `Written.read` answers in bytes, because a `Read` can't carry types that are only known while the page runs. `Link.call` does both steps.
- Text: no `mapping`, `fixed` or function types, and enums and contracts have to be written as `uint8` and `address`. An `interface X { }` wrapper isn't read. Types nest 12 deep at most.
- `create_address` and `create2_address` don't hold on Abstract, which works addresses out its own way.
