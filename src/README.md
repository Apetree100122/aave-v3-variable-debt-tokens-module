# Source directory

This directory contains the TypeScript implementation for the Aave V3 variable debt token tag service.

## Entry point

- [`main.mts`](main.mts) exports `returnTags`, the service function used to retrieve contract tags for a supported chain.

## Workflow

1. Validate the chain ID and Graph API key.
2. Send paginated GraphQL queries to the pinned Aave V3 subgraph deployment.
3. Validate reserve, Pool, underlying asset, and variable debt token addresses.
4. Clean and length-limit reserve symbols for readable public tags.
5. Detect duplicate names and return the resulting `ContractTag` objects.

This directory must be compiled with the root `tsconfig.json`; TypeScript output is written to `dist/`.
