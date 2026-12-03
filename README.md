# FirstFind

**Bug bounties for Gno.land realms, where the hunter's priority is proven on-chain.**

Built for the Gnome Tavern Hackathon. One realm, written in Gno, deployed on the Gno.land Onyx testnet.

- Live realm (Onyx testnet): https://onyx.testnets.gno.land/r/g1fhafmauxwqyeqj0stfdt6dntdunsttzfw0f9gm/firstfind
- Source: [`r/firstfind`](r/firstfind)
- Demo video: _link added after recording_

## The problem

Every bug hunter knows this answer: *"Thanks, but this is a duplicate."*

In a classic bug bounty the report sits in the project's private inbox. Only the project knows when each report arrived, so the hunter cannot check whether the "original" really came first. Rewards are promised, not held. Response times are not public. A hunter has to trust the project on every point.

For realms on Gno.land this does not have to be a matter of trust. The chain already gives us public time, escrow and code that both sides can read.

## What FirstFind does

| Problem | FirstFind |
|---|---|
| "Who found it first?" | The hunter seals the report as `sha256(salt + ":" + report)`. The block time and height of `Submit` are public priority proof, while the report itself stays private. |
| Unverifiable duplicates | `MarkDuplicate(report, original)` is refused by the realm unless the original belongs to the same program and was sealed **earlier**, and was accepted or is still pending. |
| Rewards that may never come | A program exists only with GNOT in escrow that covers its critical tier. `Accept` pays the fixed tier from escrow **in the same transaction**. |
| Projects that pull the money | Escrow can be withdrawn only after the program is closed, no report is pending, and one full triage window has passed since closing. |
| Silent triage | Each program promises a triage window. Answers after it, and pending reports already past it, are counted publicly as *late answers*. |
| Disclosure | After an answer (or 90 days of silence) the hunter can `Reveal` the text. The realm checks it against the commitment and publishes it. |

What the realm cannot do: judge a bug. Validity and severity remain the owner's decision. FirstFind makes that decision public, timed and paid.

## How to use it

Everything works from gnoweb (the function links on the realm page open the transaction helper) or from `gnokey`.

**1. A project opens a program** (tiers in ugnot, increasing; escrow sent with the call must cover the critical tier):

```sh
gnokey maketx call -pkgpath gno.land/r/g1fhafmauxwqyeqj0stfdt6dntdunsttzfw0f9gm/firstfind \
  -func CreateProgram -args "My Realm" -args "gno.land/r/me/vault: deposit and withdraw" \
  -args 200000 -args 1000000 -args 4000000 -args 15000000 -args 72 \
  -send 20000000ugnot -gas-fee 1000000ugnot -gas-wanted 30000000 \
  -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 -broadcast MYKEY
```

**2. A hunter computes the commitment offline** (never on a public node: that would show the text to the node):

```sh
python3 scripts/commit.py report.md      # prints a random salt and the commitment
```

then calls `Submit(programID, commitment)`. Keep the salt and the exact file.

**3. The owner answers**: `Accept(reportID, "low"|"medium"|"high"|"critical")`, `MarkDuplicate(reportID, originalID)` or `Reject(reportID, reason)`.

**4. The hunter discloses**: `Reveal(reportID, text, salt)`.

**Other calls**: `Fund(programID)` (anyone can top up), `CloseProgram`, `Withdraw`, and read helpers `GetProgram`, `GetReport`, `IsLate`, `TotalEscrow`, `HasActiveProgram(owner)` so other realms can show a "has a funded bug bounty" badge.

**Pages**: `:` home and hall of fame, `:program/<id>` tiers, escrow, reputation and reports in priority order, `:report/<id>` priority proof, status and disclosed text.

## Design notes

- **Payments**: coins are only accepted from direct user calls (`cur.Previous().IsUserCall()`), so `unsafe.OriginSend()` really describes coins that reached the realm, the same guard as `r/demo/defi/atomicswap`. Payouts use a `RealmSend` banker bound to the live realm.
- **Ordering**: priority is block height, then report id inside one block.
- **Anti-spam**: at most 5 pending reports per hunter per program; a commitment can be used only once; the owner cannot submit to its own program.
- **Rendering**: all user text (program name, scope, reasons, disclosed reports) goes through `p/nt/markdown/sanitize` so it cannot break out of its slot on gnoweb.
- **Storage**: `p/nt/avl` trees with zero-padded keys, so pages list items in numeric order.

## Tests

13 tests cover validation, the code-realm payment guard, tier payouts (balance checked), the duplicate rules (earlier only, same program, valid original), anti-spam, late answers, the escrow lock, reveal and render.

```sh
# from a checkout of gnolang/gno (v1.8.0), so dependencies resolve locally:
mkdir -p examples/gno.land/r/g1fhafmauxwqyeqj0stfdt6dntdunsttzfw0f9gm
cp -r <this repo>/r/firstfind examples/gno.land/r/g1fhafmauxwqyeqj0stfdt6dntdunsttzfw0f9gm/
cd examples && gno test -v ./gno.land/r/g1fhafmauxwqyeqj0stfdt6dntdunsttzfw0f9gm/firstfind
```

The full flow (create, submit twice, refused fake duplicate, accept with payout, reject, reveal) was also run with `gnokey` against a local `gnodev` chain before the testnet deploy.

## Deploy your own copy

Change the address in `r/firstfind/gnomod.toml`, `render.gno` (`self`) and the test `pkgPath` to yours, then:

```sh
KEY=mykey ./scripts/deploy.sh
```

## Roadmap

- Severity proposals by the hunter, with the owner's answer stored next to it.
- Optional third-party arbiters chosen when the program is created, for disputed severities.
- A badge package that other realms import to show their bounty status.
- Mainnet release once FirstFind has real programs on testnet.

## License

MIT
