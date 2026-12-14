# KIBAR Lite — Asset Manifest

Purpose: preserve original visual and document assets across branches, sessions, and redesigns.

## Rules
- This manifest must list source assets, not merely visual descriptions.
- Record exact repository path, source commit/branch, file type, dimensions, alpha/transparency status, and usage.
- If an asset exists only as a conversation or Library attachment, record its exact file reference and retrieval status; do not pretend it is in Git.
- A screenshot/mockup is a reference, not automatically an extractable production asset.
- No replacement or regeneration without explicit user approval.

## Known cow mascot investigation
| Item | Current evidence | Status |
|---|---|---|
| Full-body Holstein illustration attachment | Conversation file named `a_clean_vector_style_cartoon_holstein_cow_illustra.png` was found in ChatGPT file search. Earlier inspection reported checkerboard background baked into RGB image, not alpha transparency. | FOUND; NOT APPROVED AS FINAL TRANSPARENT ASSET |
| `kibar-home-cow.png` | Earlier inspection reported 300×235 RGBA but banner background pixels were included. | UNSUITABLE AS CLEAN ISOLATED MASCOT |
| Current Home cow SVG | Earlier code inspection found a face-only SVG in `.kb-hero-cow`, not the full-body cow from the user's screenshot. | NOT THE REQUESTED ORIGINAL |
| Original full-body transparent cow used in earlier Home version | Exact repository path, commit, or Library attachment has not yet been verified. | PENDING RECOVERY |

## Required recovery search
1. Search recursive Git trees for all relevant branches and historical commits.
2. Search commit history for image additions/deletions and Home banner changes.
3. Search ChatGPT conversation and Library attachments for original transparent PNG/SVG.
4. Compare candidate files visually with the user's approved Home screenshot.
5. Only then record an asset as VERIFIED ORIGINAL and reuse it.

## Asset entries
No production mascot asset is currently certified as the exact original full-body transparent cow. Do not create a substitute.
