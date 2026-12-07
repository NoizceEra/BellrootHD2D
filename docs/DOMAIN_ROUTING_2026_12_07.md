# Bellroot.fun — Domain and Multiplayer Routing
Date: December 7, 2026. Branch: `main`. **Verification is partial; external DNS registrar and Render custom-domain steps remain.**

## Public-facing topology
- `https://bellroot.fun`: Vercel project `bellroot-hd2d`, configured **308 redirect to `www.bellroot.fun`**.
- `https://www.bellroot.fun`: canonical Bellroot Web site and playable Godot Web build on Vercel.
- `wss://bellroot-coop-alpha.onrender.com/ws`: **current, tested working multiplayer WebSocket origin** hosted by dedicated Render `bellroot-coop-alpha`, service ID `srv-dcbd3fk9v7es738d5e10`. The browser connects behind the scenes; players launch co-op from Bellroot's homepage, not from Render.
- `multiplayer.bellroot.fun`: **planned branded Render alias**, not configured yet. Never switch the browser or Godot client to this name until DNS, Render certificate, and signed WebSocket handshake all pass.

## What was verified in Vercel/Render
- Vercel project ID `prj_fvGfTGUwA8OE7BfrYqe4SurDbHTC`; both `bellroot.fun` and `www.bellroot.fun` are attached and ownership **verified**. However, Vercel's DNS diagnostics mark the root **misconfigured**.
- Current DNS uses `dns1.registrar-servers.com` and `dns2.registrar-servers.com` (external registrar). Vercel itself does **not** manage this live DNS zone.
- At verification the apex `A` returned `216.198.79.1`, whereas Vercel's provider configuration recommends `76.76.21.21`. `www` has a project-specific CNAME `f8a5da08fa5bb863.vercel-dns-017.com`; Vercel says its www configuration is not misconfigured.
- Neither `bellroot.fun` nor `www.bellroot.fun` passed a successful HTTPS handshake from the connected Windows computer during the initial audit. **Do not claim SSL/domain routing is ready** until the HTTPS tests pass.
- Render's multiplayer server is live on Free, with a strong private signing key and single-use room invitations. The live `BELLROOT_ALLOWED_ORIGINS` was updated **without replacing the signing key** to `https://www.bellroot.fun,https://bellroot.fun,https://bellroot-hd2d.vercel.app`. Redeploy `dep-dcbevpnlot8c73bpu1g0` reached **live**. Public WSS remote tests passed for authorized www, apex, and legacy browser origins and denied an unapproved origin; two invited peers synchronized movement and disconnects.

## Registrar changes required (external DNS)
In the domain registrar's DNS editor for `bellroot.fun`, with the current external nameservers:

1. Set exactly one relevant **A** record at `@` to the currently recommended Vercel IP `76.76.21.21`. Remove conflicting obsolete root A/AAAA records only after reviewing what each does. If Vercel now displays a project-specific required value, follow that value instead.
2. Keep the existing working **CNAME** `www` → `f8a5da08fa5bb863.vercel-dns-017.com` unless Vercel explicitly requires a different target. Remove conflicting explicit A/AAAA records at `www`, if any; aliases should use one CNAME record at that label.
3. For a branded backend, first open [Render — Bellroot Co-op Alpha](https://dashboard.render.com/web/srv-dcbd3fk9v7es738d5e10), **Settings → Custom Domains**, and add `multiplayer.bellroot.fun`. Follow Render's exact instructions and confirm the DNS target/certificate requirement.
4. Create a registrar **CNAME** for host `multiplayer` pointing to the target specified by Render (typically the existing service hostname, `bellroot-coop-alpha.onrender.com`). Do not claim a branded `wss://multiplayer.bellroot.fun/ws` endpoint is ready merely because a CNAME resolves; Render must recognize the domain and issue its TLS certificate.
5. Wait for registrar DNS propagation and Vercel/Render validation. Vercel currently has `bellroot.fun` set to 308 redirect to `www.bellroot.fun`; preserve that unless a later deliberate decision makes the bare apex canonical.

There is no currently connected registrar DNS-write tool; these changes cannot be applied through Vercel while the domain uses external nameservers. **No domain registrar account or DNS record was modified by this development pass.**

## Application code and tests
- `web/playtest.html`: canonical and Open Graph website URLs now use `https://www.bellroot.fun`; **co-op still targets the verified Render `onrender.com` WSS endpoint** to avoid premature TLS failures.
- `render.yaml`: future manually applied Render blueprints include both branded browser origins as well as the legacy Vercel origin. The actual running service env was updated via Render.
- `multiplayer/server/test/remote_alpha_check.js`: the remote signed-room regression starts with browser Origin `https://www.bellroot.fun` and also checks apex, legacy, and unauthorized origins.

## Gate to flip branded WSS / release
- `Resolve-DnsName bellroot.fun -Type A`: Vercel-accepted address and no conflicting root records.
- `Resolve-DnsName www.bellroot.fun -Type CNAME`: the expected Vercel CNAME.
- `curl.exe -I https://bellroot.fun`: valid TLS, expected 308 redirect to `https://www.bellroot.fun`.
- `curl.exe -I https://www.bellroot.fun`: valid TLS, `200` Bellroot page, updated site version and production Git SHA.
- `Resolve-DnsName multiplayer.bellroot.fun -Type CNAME`: Render custom-domain CNAME exists; Render dashboard shows verified/valid HTTPS certificate.
- Run `multiplayer/server/test/remote_alpha_check.js` with `BELLROOT_REMOTE_ALPHA_URL=wss://multiplayer.bellroot.fun/ws` and the existing local operator signing key without exposing tokens. Then update the Web alpha endpoint and redeploy it, verifying two actual players from `www.bellroot.fun`.
- Check Vercel latest production deployment corresponds to committed `main` (earlier deployments may be READY while latest main changes are rate-limited). Passing Git tests alone does not establish that the website is live.

**Security:** Keep the existing Render signing key secret, never copy it into the browser/client or Git, and continue issuing short-lived individual invites. The current multiplayer feature is a separate private training-room prototype, not shared persistent full-world progression.
