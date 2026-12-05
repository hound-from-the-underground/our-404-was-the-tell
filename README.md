# Our 404 Was the Tell: companion material

Queries, capture procedure and templates for the article
["Our 404 Was the Tell"](https://wahukeza.com/research/our-404-was-the-tell).

| File | What it is |
|---|---|
| [queries.sql](queries.sql) | The unanswered-demand query, the "did they ever send a body" follow-up, and the weekly trend query. PostgreSQL, written against a generic two-column-family schema you can map to your own sensor store. |
| [capture-procedure.md](capture-procedure.md) | How to recover a real server's response bytes from the Internet Archive when the product itself cannot be obtained, and how to tell origin bytes from archive artefacts. |
| [classification-template.json](classification-template.json) | The per-capture record we keep: which headers are the origin's, which are the archive's, which belong to the network path, and what the capture does and does not prove. |
| [examples/root-404-error-report.txt](examples/root-404-error-report.txt) | One full capture: the root-level not-found page of a SAP NetWeaver AS Java server. The donor hostname is replaced with a placeholder; every response byte is as received. |

## What is deliberately not here

- The hostnames of the servers the captures came from. Paired with their version banners they would read as a target list for a vulnerability that is still being exploited.
- The uploaded archives from the captured attack.
- Anything describing where a decoy differs from a real server.

## Licence

Text and queries: CC BY 4.0. The example capture is a third party's server response as stored by the Internet Archive and is reproduced for research.
