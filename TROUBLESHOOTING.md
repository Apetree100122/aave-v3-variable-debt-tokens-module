# Troubleshooting

This guide covers setup, subgraph, validation, timeout, and build problems for the Aave V3 Variable Debt Tokens Module.

## Quick diagnostic checklist

Before troubleshooting, collect:

- Node.js and Yarn versions;
- chain ID;
- elapsed time;
- HTTP status or sanitized error text;
- subgraph deployment ID; and
- the first reserve ID that failed, if known.

Never include the Graph API key or authorization header in reports or logs.

## API key and authentication

### `A Graph API key is required.`

**Possible causes:**

- `null`, an empty string, or a non-string key was passed;
- whitespace surrounds or occurs inside the key; or
- `GRAPH_API_KEY` was not loaded.

**Correction:**

```typescript
const apiKey = process.env.GRAPH_API_KEY;

if (!apiKey) {
  throw new Error("GRAPH_API_KEY is not configured");
}

const tags = await returnTags("59144", apiKey);
```

Keep the key out of source control. Add real values to `.env` locally and use secret storage in CI or production.

### HTTP 401 or 403

**Possible causes:**

- the key is invalid or revoked;
- the key lacks access to the Graph gateway or deployment;
- gateway restrictions reject the runtime; or
- the key contains whitespace.

**Correction:**

1. Create or regenerate the key in the Graph API-key dashboard.
2. Confirm the key can access The Graph Network deployments.
3. Verify the key with no surrounding whitespace.
4. Rotate the key if it was exposed.

## Unsupported chain IDs

### `Unsupported Chain ID: ...`

**Possible causes:**

- a numeric value was passed instead of a string;
- the chain ID contains whitespace or a typo; or
- the network is not supported.

**Correction:**

Pass one of the supported decimal string IDs:

```typescript
await returnTags("56", apiKey);     // BNB Smart Chain
await returnTags("100", apiKey);    // Gnosis Chain
await returnTags("59144", apiKey);  // Linea
await returnTags("534352", apiKey); // Scroll
```

Add another network only after confirming an official pinned Aave V3 deployment and testing its reserve schema.

## Subgraph request failures

### `Could not read the complete Aave V3 reserve list: request failed`

**Possible causes:**

- DNS or outbound network failure;
- TLS, proxy, or certificate configuration problem;
- gateway outage or rate limiting; or
- request cancellation.

**Correction:**

1. Test HTTPS connectivity to `gateway.thegraph.com`.
2. Verify proxy and certificate settings.
3. Confirm that the pinned deployment ID is available.
4. Retry with limited exponential backoff and jitter.
5. Preserve the overall 180-second deadline and 30-second page timeout.

Gateway error text is intentionally sanitized because it can contain credentials.

### HTTP 429

The Graph gateway is rate-limiting the key or deployment.

**Correction:**

- reduce call frequency;
- reuse successful results with a short documented cache;
- deduplicate concurrent calls for the same chain;
- use bounded exponential backoff; and
- avoid retry loops that continue indefinitely.

### HTTP 502 or 503

**Correction:**

- confirm gateway and subgraph status;
- retry only a limited number of times;
- check that DNS and outbound TLS are stable; and
- avoid parallel retries that increase gateway load.

### HTTP 401 or 403

Review the API key, restrictions, account access, and deployment authorization. Rotate the key if it may have been exposed.

## GraphQL response failures

### `The Graph returned query errors.`

**Possible causes:**

- the deployment schema changed;
- a queried field no longer exists;
- an invalid pagination variable was sent; or
- the subgraph is temporarily unhealthy.

**Correction:**

1. Compare `QUERY` in `src/main.mts` with the deployment schema.
2. Confirm the fields `reserve`, `symbol`, `underlyingAsset`, `vToken`, and `pool` still exist.
3. Verify the current deployment ID.
4. Pin an approved deployment only after testing it.

Do not log GraphQL error bodies if they might contain the authorization value.

### `The Graph returned no valid reserve list.`

**Possible causes:**

- `data.reserves` is missing;
- `reserves` is not an array;
- a page exceeds the 1,000-row limit; or
- the gateway returned an unexpected JSON structure.

**Correction:**

Require this shape:

```json
{
  "data": {
    "reserves": []
  }
}
```

Then verify the deployment ID and subgraph schema.

## Pagination failures

### `The reserve cursor did not advance.`

**Possible causes:**

- reserve IDs are duplicated or out of order;
- a page repeats the prior cursor;
- the subgraph ignored `id_gt`; or
- the subgraph returned an unsorted result.

**Correction:**

1. Preserve `orderBy: id` and `orderDirection: asc`.
2. Require each row ID to be a string greater than the previous value.
3. Stop on repeated IDs rather than silently accepting duplicate pages.
4. Investigate subgraph data integrity rather than replacing IDs with array indexes.

### Pagination stops too early

A page ending with fewer than 1,000 rows is treated as the final page.

**Correction:**

- confirm the subgraph has returned a complete partial page;
- verify that the cursor value is updated for every row;
- inspect reserve IDs that are missing or duplicated; and
- avoid treating malformed data as a normal end of pagination.

## Timeouts and deadlines

### `The Aave V3 subgraph did not answer in time; no partial result is returned.`

**Correction:**

- check DNS and gateway latency;
- confirm subgraph indexing health;
- reduce concurrent calls;
- retry slowly with a total deadline; and
- do not return partial tag arrays.

Current limits:

- 180 seconds for the complete operation;
- 30 seconds per HTTP request; and
- 1,000 reserves per page.

Increase limits only if downstream callers can handle the added latency and partial-failure behavior.

## Address validation

### `Invalid variable debt token address in the Aave V3 subgraph response.`

This also applies to underlying asset and Pool addresses.

**Possible causes:**

- the value is not a 40-byte hexadecimal address;
- it uses the wrong EVM data shape;
- the value is uppercase, checksummed, or malformed; or
- the subgraph returned the zero address.

**Correction:**

1. Inspect the reserve ID associated with the failure.
2. Verify subgraph data and indexing lag.
3. Confirm the Aave contract exists on the selected chain.
4. Fix or filter malformed subgraph records rather than weakening validation.

Address checks intentionally reject the zero address.

## Symbol and tag issues

### A reserve is omitted

A reserve is omitted when its symbol is empty after Unicode normalization and sanitization.

**Correction:**

1. Inspect the reserve ID and raw symbol safely.
2. Verify token metadata in the subgraph.
3. Correct the deployer's token metadata if appropriate.
4. Wait for subgraph reindexing and retry.

Do not generate a tag for an address with ambiguous or missing metadata.

### `Two variable debt tokens on ... would share the tag ...`

**Possible causes:**

- two symbols normalize to identical text;
- control or Unicode characters are removed;
- sanitization strips distinguishing content; or
- genuinely different tokens use duplicate symbols.

**Correction:**

1. Review both reserve IDs and addresses.
2. Determine whether the public symbol is valid and unique.
3. Add a documented disambiguation policy before changing tags.
4. Do not append random suffixes.

### A tag is truncated

The full name is truncated when it exceeds 50 characters.

**Correction:**

- verify that the reserve symbol is valid;
- inspect downstream consumers' tag constraints; and
- change truncation behavior consistently after compatibility review.

## Deduplication and completeness

### One address appears unexpectedly

Tags are stored in a `Map` keyed by variable debt token address. Duplicate addresses replace earlier matching entries.

**Correction:**

1. Check for duplicate reserve records.
2. Confirm that reserve metadata is consistent.
3. Reject inconsistent duplicate metadata rather than silently choosing a row.

### `The Aave V3 subgraph for ... returned no variable debt tokens.`

**Possible causes:**

- the deployment has no reserves;
- every reserve has an empty cleaned symbol;
- vToken values are null;
- an address validation step failed; or
- the deployment is wrong or stale.

**Correction:**

Do not replace this error with an empty array. Verify deployment selection and subgraph synchronization, then retry after the data is available.

## Build and TypeScript errors

### Cannot find a package

```bash
rm -rf node_modules dist
yarn install
yarn check
yarn build
```

Do not edit `yarn.lock` manually unless resolving a reproducible dependency update.

### Node.js module or export errors

The package uses ESM and `.mts` source files.

**Correction:**

- use Node.js 20 or newer;
- run `yarn build` before importing `dist/main.mjs`;
- use an ESM-compatible runtime or bundler; and
- preserve `"type": "module"` in `package.json`.

### Compiler output is missing

```bash
yarn clean
yarn build
ls dist
```

Confirm `tsconfig.json` includes the source files and writes JavaScript and declarations to `dist/`.

## Performance

### Slow calls

1. measure DNS and gateway latency separately;
2. identify slow pages during pagination;
3. reduce concurrent calls for the same subgraph;
4. avoid serial processing outside the implementation; and
5. confirm gateway and subgraph health.

Do not remove the overall deadline because an indefinitely running call can block its consumer.

### Repeated calls

For immutable or slowly changing data, cache successful results for a short, documented TTL. Deduplicate concurrent requests for the same chain and deployment.

Cache keys must include chain ID and deployment ID. Never place API keys in cache keys or cache storage filenames.

Validate cached payloads as strictly as fresh subgraph responses.

## Security

- Never commit `.env` or real Graph API keys.
- Use CI secrets or a runtime secret manager.
- Remove exposed keys from shell history and logs.
- Rotate a key immediately if it appears in source control or public output.
- Do not log GraphQL response bodies containing credentials.
- Preserve address, cursor, GraphQL shape, and public-text validation.
- Review dependency and lock-file updates in pull requests.

## Reporting an issue

Include:

- Node.js and Yarn versions;
- chain ID;
- HTTP status or sanitized error text;
- elapsed time;
- subgraph deployment ID;
- first failing reserve ID, if available; and
- expected and returned tag counts.

Exclude the API key, Authorization header, `.env` contents, and private network configuration.
