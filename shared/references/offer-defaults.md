# Locked client defaults

Standing constraints. Apply to every offer creative unless the user overrides
them explicitly in the current request.

## Framing
- No percentage-off language. None. Not in VO, on-screen text, headline, or
  primary text. Convert to inclusion or access per the reframe table in
  `offer-architecture.md`.
- No "sale", "save", "discount", "deal", or "lowest price".
- The offer is scarce, not cheap. Every asset says so structurally.

## Current offer parameters
- Limit: 20
- Runs through: September 30
- Window: 30 days from September 1

## Batch sizing by cap
The standard eight-asset matrix assumes an uncapped offer. Capped offers do not
get it. Overbuilding a capped offer spends budget finding a winner in a window
that closes before the data matures.

| Cap | Assets | Formats | Note |
|---|---|---|---|
| Under 25 | 4 | 1 | One per hook angle. Tight radius, small budget. |
| 25 to 100 | 8 | 2 | Standard matrix. |
| Uncapped | 8, then scale winners | 2 | Refresh presenter every two weeks. |

## Countdown mechanic, required on capped offers
The remaining count is a creative variable, not a static number. Plan the
refresh cadence at build time:

1. Launch asset states the full cap.
2. At roughly half filled, regenerate the anchor frame with the new number and
   re-render. Same script, same presenter, new count.
3. Final week, the count plus the date carries the whole close beat.

No reshoot required. Only the anchor frame changes. Budget one regeneration
cycle per week of the window.

Never state a remaining count the practice has not confirmed. A fabricated
countdown is the fastest way to lose the account.
