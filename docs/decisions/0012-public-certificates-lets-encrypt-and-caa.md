# 0012. Public certificates: Let's Encrypt only, with a matching CAA record

- Status: accepted
- Date: 2026-11-30

## Context

ADR 0011 left one thing open for the real server (roadmap 1.3, piece 6): which public authority
signs the certificates, and what the domain's CAA record says.

Two settings have to agree:

1. **Whom Caddy asks.** With only an `email` line, Caddy 2.11.9 uses two authorities: Let's
   Encrypt, and ZeroSSL as a fallback. Seen on the lab on 2026-11-30: `caddy adapt` turned the
   production Caddyfile into two `issuers` entries. Caddy's documentation says the same about
   the `acme_ca` option ("Default: ZeroSSL and Let's Encrypt's production endpoints", read
   2026-11-30).
2. **Whom the domain allows.** A CAA record in DNS lists the authorities that may issue
   certificates for the domain; every public authority must check it and refuse if it is not
   listed. Neither zone has one yet.

If the two disagree, the fallback authority is asked and has to refuse.

## Options considered

1. **Let's Encrypt only.** Named in the Caddyfile, and the CAA record lists only
   `letsencrypt.org`. One authority to explain and to watch. Cost: no fallback if Let's Encrypt
   is unavailable when a certificate is due for renewal.
2. **Caddy's default pair**, with a CAA record listing both. More resilient. Cost: a second
   authority's terms, limits and CAA name to verify and keep current, for a failure that
   renewal's early start already covers in most cases.
3. **No CAA record.** Nothing to keep in step. Cost: any public authority may issue for the
   domain, and the roadmap item stays open.

## Decision

Option 1.

- The caddy role gets `caddy_acme_ca` (default: Let's Encrypt's production directory) and the
  template writes it as the global option `acme_ca`, in the production half only.
- Both zones (`vadymherman.dev`, `vadymherman.com`) get `CAA 0 issue "letsencrypt.org"` at the
  zone's top; names below it (`www`) inherit it. DNS is managed by hand in Cloudflare, so this
  record is not in the repository.

## Consequences

- Verified on the lab with `caddy adapt` (Caddy 2.11.9): before the change two issuers, after it
  one, with `ca` set to `https://acme-v02.api.letsencrypt.org/directory`.
- The lab cannot test the rest: asking a public authority, the CAA check and renewal are first
  seen on the VPS. A rehearsal that cannot hit rate limits is possible there with Let's
  Encrypt's staging service (`-e caddy_acme_ca=https://acme-staging-v02.api.letsencrypt.org/directory`);
  its certificates are not trusted by browsers.
- No fallback: if renewal keeps failing, the certificate expires. Until monitoring exists
  (roadmap 3.1, TLS-expiry alert) nobody is told. Caddy starts renewing well before expiry; the
  exact window was not checked here.
- Found while testing this change: the template's `{% if caddy_tls_internal %}` treated the
  text `false` (what `-e caddy_tls_internal=false` passes) as true and wrote the lab's
  private-authority block. Now `| bool`, like `caddy_upgrade`. The inventories were not affected
  (they hold real booleans).
- Cloudflare adds to the record unless told otherwise (seen 2026-11-30). With its Universal SSL
  feature on (the default), the one record we added was answered as ten: `issue` and
  `issuewild` for `letsencrypt.org` plus `comodoca.com`, `digicert.com`, `pki.goog` and
  `ssl.com`. The dashboard shows only our record, with a warning sign ("Cloudflare will respond
  with additional CAA records"); `dig` shows the truth. Cloudflare's documentation describes the
  behaviour and no switch for it. Universal SSL was then disabled on both zones (SSL/TLS → Edge
  Certificates), which is safe here because no record uses Cloudflare's proxy (ADR 0005); after
  that both zones answer with `0 issue "letsencrypt.org"` only. If the proxy is ever switched on
  (roadmap 3.6), Universal SSL has to be enabled again first, and the extra entries return.
  Check at any time: `dig +short CAA vadymherman.dev @jerome.ns.cloudflare.com`.
- Not done, possible later (step 1.6): `issuewild ";"` to forbid wildcard certificates, and
  binding the CAA record to our ACME account (`accounturi`).
