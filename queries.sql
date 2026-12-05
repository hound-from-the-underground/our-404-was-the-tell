-- Our 404 Was the Tell: the three queries.
-- PostgreSQL. Map the names to your own store:
--
--   http_events(source_ip inet, seen_at timestamptz, method text, path text,
--               served boolean, body_bytes integer)
--
--   served     = true when the decoy had a real answer for the request,
--                false when it fell through to its not-found page.
--                If your honeypot does not record this, add it first: it is one
--                boolean set at the point where the server chooses between a
--                recorded response and its own 404.
--   body_bytes = length of the request body as received (0 when none).

-- 1. Unanswered demand: what is the fleet asked for that it cannot answer?
--    Digits are collapsed so per-request identifiers do not split one probe
--    into thousands of rows. Rank by distinct sources, never by request count.
SELECT regexp_replace(path, '[0-9]+', 'N', 'g') AS normalised_path,
       count(DISTINCT source_ip)                AS sources,
       count(*)                                 AS requests
FROM   http_events
WHERE  served = false
  AND  seen_at > now() - interval '30 days'
GROUP  BY 1
ORDER  BY sources DESC
LIMIT  50;

-- 2. The follow-up that turns a volume number into an argument:
--    of the sources that asked for one unanswered path, how many ever sent
--    a request body to any decoy, on any path?
WITH askers AS (
    SELECT DISTINCT source_ip
    FROM   http_events
    WHERE  path = '/developmentserver/metadatauploader'   -- the path under test
      AND  seen_at > now() - interval '30 days'
)
SELECT count(*)                                            AS sources,
       count(*) FILTER (WHERE sent_body)                   AS ever_sent_a_body,
       count(*) FILTER (WHERE NOT sent_body)               AS never_sent_a_body
FROM (
    SELECT a.source_ip,
           EXISTS (SELECT 1
                   FROM   http_events e
                   WHERE  e.source_ip = a.source_ip
                     AND  e.body_bytes > 0) AS sent_body
    FROM   askers a
) s;

-- 2b. For the few that did send a body: what was it aimed at?
--     (This is how we learned that none of the bodies were SAP-shaped.)
SELECT e.source_ip, e.method, e.path, e.body_bytes, e.seen_at
FROM   http_events e
WHERE  e.body_bytes > 0
  AND  e.source_ip IN (SELECT DISTINCT source_ip
                       FROM   http_events
                       WHERE  path = '/developmentserver/metadatauploader')
ORDER  BY e.source_ip, e.seen_at;

-- 3. Is it background or a step change? Distinct sources per week.
SELECT date_trunc('week', seen_at) AS week,
       count(DISTINCT source_ip)   AS sources
FROM   http_events
WHERE  path = '/developmentserver/metadatauploader'
GROUP  BY 1
ORDER  BY 1;
