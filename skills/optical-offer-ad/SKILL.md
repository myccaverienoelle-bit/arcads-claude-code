---
name: optical-offer-ad
description: Build paid offer creatives for a luxury optometry or optical practice using Arcads plus Seedance 2.0. Use this skill whenever the user mentions an offer, a promo, a special, a package, a bundle, a booking push, or a paid ad for an optometrist, optical shop, eyewear retailer, or eye care practice. Also use it when the user drops a competitor's offer ad and says clone it, or asks for hook variants, a creative batch, or ad copy for an optical offer. Runs the optical claims gate, builds the four-hook variant matrix, and returns scripts, on-screen text, disclosures, and platform copy.
---

# Optical offer ad

## Load first
- `shared/references/offer-defaults.md` (locked constraints, read this first)
- `shared/references/offer-architecture.md`
- `shared/references/compliance-gates.md` (Optical section)
- `shared/references/house-voice.md`
- `shared/references/seedance-grammar.md`

## Step 1. Get the offer in writing
Do not proceed on a verbal or paraphrased offer. Required before anything else:

1. The exact offer, worded as the practice would honor it.
2. The limit. Quantity, appointments available, or per-patient cap.
3. The expiry date.
4. Every condition attached. New patients only, complete pair required,
   cannot combine, and so on.
5. Whether the offer touches a medical service or is retail optical only.
6. The practice name and the booking destination.

If any of the six is missing, ask for it. Do not invent a limit or a date. A
fabricated expiry on a live ad is a real problem for the practice.

## Step 2. Run the gate
Check the offer against the Optical section of the gates file. Report each
blocked or conditional item by name and say what would clear it. Do not offer a
softened rewrite of a blocked clinical claim. For conditional items, ask for the
practice's written sign-off and hold the run.

## Step 3. Reframe for register
Run the offer through the luxury reframe table before writing a word of script.
Present the original and the reframe side by side and let the user pick. If they
keep the markdown framing, that is their call, write it as given.

## Step 4. Build the matrix
Size the batch off the cap using the table in `offer-defaults.md`. Do not
default to eight. A capped offer under 25 gets four assets, one per hook angle,
single format. Plan the countdown refresh cycle at the same time.
Write all four hooks before writing any full script. Present the hooks alone for
approval. This is the cheapest place to kill a bad angle.

## Step 5. Anchor frames
For every format, generate the opening frame with Nano Banana first and present
it. Check specifically for:
- Garbled text on any frame, lens, case, or signage
- A real eyewear house's logo appearing on a generated frame
- Anything that reads as a clinical result

Approved frames become the anchor reference for the video call.

## Step 6. Scripts and generation
Write each script to the beat map. Present all eight for approval as a set, not
one at a time. On approval, report estimated credit cost, fire the Arcads calls,
poll, download to `output/<practice>/<offer-slug>/<date>/`, stitch.

## Step 7. Return the deliverable
Per asset: VO by beat, on-screen text block, the disclosure line, platform
primary text and headline. Plus one testing note naming which variable each
asset isolates.

## Format library
**Presenter to camera.** Generated presenter states the offer. Highest CTR,
fastest fatigue. Refresh every two weeks.
**Product-led.** Frames, cases, lens texture, counter surfaces. VO over. Slower
fatigue, better for evergreen offers.
**Room and appointment.** The space, the chair, the styling bar. Sells trust,
which is the real objection on a high-ticket optical purchase.
**Static-to-motion.** Frame-to-frame from a product still to a lifestyle shot.
Cheapest asset in the batch. Use it as the control.

## After a batch performs
Commit the winning prompt as `optical-<hook-angle>-<format>` so the angle is
callable next offer. Note the render settings and reference layout in the skill.
