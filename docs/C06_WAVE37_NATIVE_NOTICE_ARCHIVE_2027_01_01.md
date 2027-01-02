# C06 Wave 37 — portable Windows credit and notice archive gate

This is packaging tooling for a **private, reviewed native release candidate**, not permission to distribute Bellroot or a declaration that C06 is complete. Current runtime/art/server are unchanged. The five-chapter campaign remains the acceptance target. Latest Web production and staged candidates are unchanged by this tool.

## Use after an official Windows export

The existing official Godot 4.7.2 Windows Standalone export and exact independent executable/PCK hash receipts are prerequisites, not replaced by this helper. An example with PowerShell paths:

```powershell
python tools/package_native_release.py --exe <reviewed-export>/Bellroot.exe --pck <reviewed-export>/Bellroot.pck --output <new-local-folder>/Bellroot.zip --source-revision <full-tested-runtime-commit> --exe-sha <verified-lowercase-EXE-SHA256> --pck-sha <verified-lowercase-PCK-SHA256>
```

The output parent must exist and be on a filesystem supporting hard links. A never-before-used ZIP path is required. If reviewed attribution metadata was committed separately after the exact runtime build, pin the approved full metadata source commit with `--notice-revision`; the receipt differentiates the runtime and notice source. A private older build whose exact source object is in a different local Git repository can be checked through `--runtime-repo`, a read-only Git lookup. The runtime/tree identity and independent artifact hashes must refer to the very same reviewed pair; the helper verifies these values, but does not independently reproduce the export from source.

The helper includes only seven explicitly named flat entries: Bellroot.exe, Bellroot.pck, START_HERE.txt, credits.html, THIRD_PARTY_NOTICES.txt, OFL.txt, release-manifest.json. It verifies x86_64 PE and 4.7.2 PCK headers and SHA-256 before packaging. The exact already-reviewed Git notice and OFL bytes are copied; the readable UTF-8 credits page is adapted only by removing web navigation and converting the two local notice links to same-folder links. This opens offline after extraction without a server. START_HERE explains both play and attribution access. No unrelated source files, local saves, server configuration or unverified teaser audio are copied. No network access is needed.

The new archive is written to a private temporary staging directory on the same volume and fully re-read before atomic non-overwriting publication to the selected **local** path. The ZIP manifest records source revision/tree, separate notice commit, member sizes/hashes and engine; the verifier checks the exact member allowlist, all CRCs on full streaming reads, file size, SHA-256, and manifest equality. The proof ZIP uses stored members to avoid adding compression CPU to concurrent gameplay QA; if a final native delivery uses another compression method, its independent final artifact size/CRC/SHA and extraction/launch checks remain required. No native packaging claims are made for the Web path.

The focused native archive contract tests are now explicitly part of the existing M1–M25 native CI workflow. These tests use synthetic PE/PCK fixtures and the actual pinned notice text, and reject wrong hash, wrong engine/architecture, missing or extra entries, same-size tampering, invalid revision and existing output path. This does not require a fresh engine build or entitlement claim. The prior Web credit suite is unchanged.

## Remaining C06 gates

This closes the scripted sidecar assembly gap, not the entirety of native attribution accessibility. An exact final release EXE/PCK must be independently exported, archived, extracted/launched and owner-playtested with the final license route available. Native in-game or launcher integrated navigation and physical device/screen-reader accessibility remain open as applicable. Existing Wave36 audit of 102 engine components/19 complete license texts and OFL is retained. Asset-specific ownership/licensed commercial-use evidence (including externally recorded narration/bed source provenance, papercraft sources and any AAC promo) is still open; do not infer broad rights clearance from this archive. No new audio generation, external download, deployment or public upload.
