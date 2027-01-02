# Connect button

`blood3.connect` is a "Connect wallet" button with everything behind it: the wallet list, phones, networks and the account. It's a package of its own in `connect/`, and it only uses what any page can use.

## Put it on a page

```blood
struct Shop { wallet: blood3.connect.Connect = blood3.connect.Connect { } }

impl blood3.Page for Shop {
    fn view(mut p: Shop, mut link: blood3.Link) -> html.Html { html"<main>${p.wallet.view(mut link)}</main>" }

    fn on(mut p: Shop, mut link: blood3.Link, event: blood3.Event) {
        if p.wallet.on(mut link, event) { return }
        // your own events
    }
}
```

Add `Dep { name: "blood3.connect" }` to your `package.blood`, and put `blood3.connect.css(blood3.connect.light())` in your site's `css`. [`examples/connect`](../examples/connect/connect.blood) is a whole page: `blood run connect.main`.

Everything it adds to the page starts with `b3`: events, classes and ids. `on` returns false for anything else.

## Settings

```blood
blood3.connect.Connect {
    inline: true,                      // a panel in the page, in place of a button and a dialog
    label: "Connect",
    chains: [mainnet, base],           // a network picker
    names: .Some(mainnet),             // ENS names
    balance: true,
    sign_in: .Some(blood3.SignIn { nonce }),   // then follow link.signature()
}
```

List the chains in `chains` and `names` in your site's `chains` too. Phones show up by themselves when the page has `walletconnect`, with `allow: [blood3.RELAY]`.

| | |
| --- | --- |
| `view(mut link)` | The button. Draw it once |
| `on(mut link, event)` | Takes its own events, and says whether it did |
| `why(link)` | `link.why()`, unless the panel is already saying it |
| `is_open()` | Whether the dialog is open |
| `css(look)`, `light()`, `dark()` | The styles |
| `contrast(a, b)`, `readable_on(color)` | The color sums it uses |

## Looks

```blood
blood3.connect.css(blood3.connect.Look { ink: "#3b1f0b", paper: "#f6e9c9", accent: "#c4421a", corners: 0, border: 3, gap: 20, width: 440, font: "Georgia, serif" })
```

Text on the main button is black or white, whichever reads better. If `ink` is too faint on `paper`, that becomes black or white too, so text always has a contrast of at least 4.5.

## Good to know

- The dialog is the browser's own, opened by the button itself. Focus stays inside, Escape closes it, and focus goes back to the button. This takes Chrome 135, Firefox 144 or Safari 26.2. Older browsers show the same dialog as a popover: Escape still works, but Tab can leave it and pressing outside doesn't close it. Chrome notes in its console that it ignores the older way.
- When a wallet connects, the dialog closes by itself. No key was pressed, so the browser doesn't move focus. The next Tab lands on the account button.
- Only the first element with `data-key="Escape"` hears the key. Draw the button before any other on your page.
- There's no copy button, because a page can't reach the clipboard without more JavaScript. Press the address to select it, or Tab to it.
- A wallet's own id appears under its name when two wallets share a name, when a name has letters that can look like others, and when a name had to be cleaned up. Wallets choose their ids too, so an id is a hint and not proof.
- If the wallet refuses to change network, the page goes back to the network it was on.
- A wallet that sends no picture gets a plain square with the first letter of its name. A picture that turns out to be broken leaves its place empty.
- The box is as tall as what's in it, up to 600 pixels, then the list scrolls. Messages have their space kept free, so it doesn't jump while someone is connecting.
- `balance` counts as one of the page's reads, so `link.reads()` waits for it.
- A page can't tell which network the wallet is on, only that it's the wrong one. So the page doesn't follow when someone picks another of its networks inside the wallet. It offers to switch back.

## Size

On the tip jar, the button in place of its own connect buttons adds about 104 KB of WebAssembly, 40 KB compressed. That includes ENS names and QR codes, even when they're off.
