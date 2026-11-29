# tv-sources

Merged IPTV live-source playlist for FongMi / TVBox, regenerated from public
upstream lists.

## Use

Add this URL as a **live source** (设置 → 直播 → 直播源):

    https://lanebyte.github.io/tv-sources/merged.m3u

## What it is

`merged.m3u` is generated, not hand-written. Upstreams are
`best-fan/iptv-sources`, `iptv-org/iptv` and `Guovin/iptv-api`; every line was
downloaded and its first media segment pulled and measured before being kept.

Channels are grouped by genre via `group-title`, and each channel keeps at most
two lines. Repeated names inside a group are intentional — the same channel
carried by different upstreams is what the player's source switching falls back
through.

## Mirrored TVBox config

Upstream `qist/tvbox` publishes `jsm.json` together with a recompiled
`spider.jar` almost every day, and the jar is referenced by a relative path.
jsDelivr refuses to serve `.jar` files, so the app fails to start whenever the
spider changes and its cache goes stale.

`jsm.json` and `spider.jar` here are a mirror with the `spider` field rewritten
to `./spider.jar` and the jar's real md5. Point the app at:

    https://lanebyte.github.io/tv-sources/jsm.json

`scripts/sync-tvbox.sh` does the mirroring; `.github/workflows/sync-tvbox.yml`
runs it daily (and on manual dispatch). The jar is 1.7 MB and changes almost
every day, so the workflow amends the tip commit and force-pushes instead of
appending — the repository stays a few MB. History here carries no meaning:
upstream keeps it.
