# Wave 51: exact public compressed startup budget (Jan 2, 2027 MST)

Read-only production check from isolated cloud at main 495438d1101647dd98ba21f38fd03a8b6137be7c. Public release.json identifies approved Waves 37–49 artifact 3c207e99eff69982c3da6729a96a78d332d53437; its world endpoint remains empty. No production action or runtime, artwork, save or gameplay change. The host-load interruptions in Waves 49–50 prompted a separate cloud performance lane rather than another heavy local campaign attempt.

Two real separate HTTP 200 GETs explicitly requested Brotli and curl decoded each full body. Both decoded SHA256 values match trusted release receipts exactly, not merely a content-length estimate. Actual `size_download` totals:

| Role | Brotli response body | Decoded bytes |
| --- | ---: | ---: |
| index.pck | 57,204,965 | 59,749,844 |
| index.wasm | 9,550,647 | 39,514,754 |
| Total minimum | 66,755,612 | 99,264,598 |

The earlier public Wave 33 measurement was 67,993,601 bytes for these same two roles. Current measured reduction is 1,237,989 bytes (about 1.82%); the 35,000,000-byte aspiration remains unmet by at least 31,755,612 bytes. These are response-body byte counts only (no HTTP/TLS overhead, landing assets, other downloads, later packs, real device, shader/first-playable time or FPS conclusion). The exact current PCK is already 95.74% of its decoded size on wire, so merely changing compression cannot credibly bridge the gap. Do not weaken M25 or the owner's goal.

New developer-only `tools/startup_wire_receipt.py` validates pinned release commit + both decoded artifact SHA256s, final HTTP 200 Brotli headers, no redirects/partial response, complete curl counts, Content-Length if present, and both required roles. An opt-in `--enforce` exits 1 when this **lower bound** exceeds an explicit decimal-byte limit, invalid receipt exits 2. A pass below the limit does not certify the full first-playable transfer. 13 unit tests pass, including corrupt body, wrong release, wrong encoding, partial response, proxy response, redirects, duplicate encoding, invalid measured count and failed curl controls. Actual release receipt passes provenance and correctly fails enforced 35MB lower-bound test (exit 1). No inference from stale prior pack or source-only file sizes.

Actual PCK inventory: 4,773 entries; model payload 16,909,606 bytes, layers 11,006,524, heroes 4,833,358, VFX 4,443,978, ambience 3,236,500, enemies 3,001,271. Exact duplicate entry payloads save only 958 bytes (3 groups), so duplicate-offset repacking is not a material solution. These are decoded categories, not additive Brotli savings. Models/wardrobe/visual effects are the highest-value future streaming investigation; preserve authored art, current batching and route/gear/remote-player visibility. A finale-only track was identified but not moved: exact runtime closure and mounted playback need verification. No art/runtime changes made. Next: prioritize dependency-safe, measured region/wardrobe streaming and real device frames; continue north sluice when host is quiet. Full C02, C04 wire/physical, C05 hosted and C06 owner/rights remain open.
