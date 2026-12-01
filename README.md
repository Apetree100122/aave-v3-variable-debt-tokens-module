# Aave V3 Variable Debt Tokens Module

Address tags for Aave V3 variable debt token contracts, generated from Aave's official subgraphs on The Graph Network.

## Overview

This package implements an `ITagService` that reads reserves from pinned Aave V3 subgraph deployments. For each reserve it emits a public name tag and metadata for the reserve's variable debt token, while excluding empty or malformed records.

Supported chains:

| Chain ID | Network |
|---:|---|
| `56` | BNB Smart Chain |
| `100` | Gnosis Chain |
| `59144` | Linea |
| `534352` | Scroll |

## Prerequisites

- Node.js 20 or newer
- Yarn (a `yarn.lock` is included)
- A Graph Network API key

## Install

```bash
corepack enable
yarn install
```

## Build

```bash
yarn build
```

The TypeScript compiler writes JavaScript to `dist/`.

## Usage

Call the exported `returnTags` function with a supported chain ID and Graph API key:

```typescript
import { returnTags } from "./dist/main.mjs";

const tags = await returnTags("59144", process.env.GRAPH_API_KEY ?? "");
```

`returnTags` returns an array of `ContractTag` objects. A Graph API key is required, and unsupported chain IDs or invalid subgraph responses produce descriptive errors.

## Output

Each result identifies the token with a CAIP-10-style contract address and includes:

- a public name tag such as `V3 USDC Variable Debt`;
- the Aave project name;
- the Aave application link; and
- a note describing the variable debt token, Pool, and underlying asset.

Tags are deduplicated by token address and checked for duplicate public names within a chain.

## Repository layout

- `src/main.mts` — Graph query and tag-generation implementation.
- `package.json` — package metadata, dependencies, and build script.
- `tsconfig.json` — strict TypeScript and Node.js module configuration.
- `.gitignore` — generated and dependency directories excluded from Git.
- `yarn.lock` — reproducible dependency versions.

## Development notes

- Subgraph deployments are pinned to deployment IDs in `src/main.mts`.
- Reserve pagination uses the reserve ID as the cursor.
- Requests are limited to a 180-second overall deadline and a 30-second per-request timeout.
- Symbol and address data is normalized and validated before tags are returned.

## License

MIT
