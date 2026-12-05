# Capturing a server you cannot obtain

A procedure for recovering real response bytes of a product from the Internet Archive. We used it for SAP NetWeaver AS Java, for which no trial or download exists. It contacts only `web.archive.org`; no target system is ever touched.

## 1. Find hosts that run the product

The archive's index (CDX) lists captures per host. It cannot be searched by path across hosts, so you need hostnames first.

Read a public scan index for pages that carry the product's banner or title. We read urlscan.io's public search for the server banner and the product's page title. Read only: do not submit scans, and do not contact the hosts.

## 2. List what the archive holds for a host

```
curl 'http://web.archive.org/cdx/search/cdx?url=<host>/*&output=json&fl=timestamp,original,statuscode,mimetype'
```

Look for the pages you need: the root redirect, the logon page, and above all error responses (404, 401, 500). Error pages are usually product constants with no organisation content, which makes them the most useful and the least sensitive.

## 3. Fetch in raw replay mode

A normal Wayback URL rewrites links and injects a toolbar. Insert `id_` directly after the timestamp to get the response as stored:

```
curl -sS -D headers.txt -o body.bin \
  'https://web.archive.org/web/<timestamp>id_/<original-url>'
```

Do not follow redirects. One GET per capture. Save the request you sent, the response head and the body together, unedited.

The archive re-emits the origin server's response headers with the prefix `x-archive-orig-` (it does so in normal replay too; what `id_` adds is the unmodified body). Together they turn an archived page into a capture of the server.

## 4. Classify every header

For each capture, sort the response headers into three groups and record the result (see `classification-template.json`):

| Group | How to recognise it | Use |
|---|---|---|
| Origin | Prefixed `x-archive-orig-` | Evidence of what the server sent |
| Archive | Unprefixed headers set by the archive's own web server: `Server`, `Date`, `Content-Type`, `Content-Length`, `link`, `memento-datetime`, caching headers | Never copy |
| Transit | Headers added on your own network path (proxies, ISP caches) | Never copy; scrub before sharing |

Watch for a fourth case: the origin may sit behind its owner's reverse proxy. Headers such as a content security policy naming the organisation's hostnames arrive with the `x-archive-orig-` prefix but are the proxy's, not the product's.

## 5. Know what the method cannot give you

- **Header order and casing.** The archive stores headers in its own order and lower-cases names. We found one origin's three `Set-Cookie` lines interleaved with archive headers, which proves the original order is gone.
- **`Location` on redirects.** The archive rewrites it into its own namespace and emits no original copy. The original target survives inside the rewritten URL, so path, host and port are recoverable. Whether the header was relative or absolute is not.
- **`Content-Type`.** If there is no `x-archive-orig-content-type`, the content type you see is the archive's. Treat it as unknown. We had a test pass against one of these before we noticed.
- **Transfer coding.** Where the archive re-compressed a body, the origin's chunking and compression are not recoverable.
- **Pages nothing links to.** Crawlers follow links. An endpoint that only attackers and administrators visit will not be archived. Enumerate the full capture list of a well-crawled host to prove the absence instead of assuming it.

Keep "not captured" and "captured as absent" apart. A redirect target that shows no port, fetched through a rewriter that preserved a port elsewhere, is positive evidence that the server sent none.

## 6. Prove a constant before you serve it

If the same page from two unrelated hosts, ideally years apart, has the same SHA-256, it is a product constant and can be reproduced verbatim. If the hashes differ, diff them: the differences are the per-host fields.

## 7. Pseudonymise before you store or share

A directory of real hostnames next to their version banners is a target list. Replace hostnames with stable placeholders (one donor, one placeholder, so cross-host comparisons still work). Do not edit response bodies; record their hashes before and after to prove it. Keep the mapping outside the repository. Guard against regressions with a test that looks for hostname-shaped strings outside your placeholder space, not with a list of the removed names, which would re-commit them.

## 8. Let the capture outrank everything else

Where a capture disagrees with vendor documentation, a forum consensus or your own notes, the capture wins, for the bytes it actually contains and no further.
