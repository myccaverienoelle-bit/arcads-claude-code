# Seedance 2.0 prompt grammar

Reference syntax for Arcads API calls. Read before constructing any prompt body.

## Reference slots
Inline tokens resolve against uploaded assets:
- `image1` ... `image9` (up to 9 stills)
- `video1` ... (reference or continuation source)
- `audio1` ... (voice reference for cloning delivery)

Each reference must be given an explicit job in the prompt. An unassigned
reference gets used arbitrarily and is the most common cause of a bad generation.

Bad:  "make an ad with image1 image2 video1"
Good: "Take the pacing and framing from video1. Replace the product with image1.
       Use image2 as the environment. Deliver the dialogue in the voice of audio1."

## The five moves
| Move | Inputs | Use for |
|---|---|---|
| Product swap | video1 + image1 | Cloning a source ad onto your SKU |
| Continuation | video1 (a clip you already generated) | Breaking the 15s ceiling, same actor and light and voice |
| In-place edit | video1 + instruction | Removing rigs, logos, production mistakes |
| Frame-to-frame | image1 (start) + image2 (end) | Timelapse, transformation, build reveals |
| Voice clone | audio1 + image1 | Your own VO delivered by a generated presenter |

## Cost and quality defaults
- Render at 480p unless the client asked for broadcast. Half the credits, and it
  reads less synthetic on a phone than 720p does.
- Clip length 4 to 15 seconds. Cost scales with duration.
- Longer than 15s: generate clip 1, download, pass it back as `video1` with a
  continuation instruction. Repeat. Stitch with ffmpeg at the end.

## Text integrity
On-product text garbles often. Mitigation, in order:
1. Generate the opening frame with Nano Banana first.
2. Present that still for approval.
3. Pass the approved still as the anchor reference for the video call.

Never let a client see an unreviewed first frame with their logo on it.

## Parallelism
One project folder, multiple Claude Code sessions. Each session clones a
different source ad. Do not run two sessions against the same output directory.
