# Changelog

This file records the repository file changes made during the documentation and build-configuration updates.

## 2026-12-01

### Added

- `README.md` — added project overview, supported chains, prerequisites, installation and build instructions, usage example, output description, repository layout, and development notes.
- `src/README.md` — documented the source directory, entry point, and tag-generation workflow.
- `.env.example` — added a placeholder for the required `GRAPH_API_KEY` environment variable. Do not put a real API key in this file.

### Updated

- `.gitignore` — expanded ignored patterns for dependencies, build output, coverage, local environment files, logs, TypeScript cache files, and common editor/OS files; `.env.example` is explicitly kept trackable.
- `package.json` — pointed the package entry point and declarations at `dist/`, specified Node.js 20+, added repository metadata, and added `check` and `clean` scripts alongside `build`.
- `tsconfig.json` — set `src/` as the compilation root, retained `dist/` as the output directory, enabled declaration generation, and scoped compilation to `.mts` source files.

### Notes

- Build with `yarn build`; type-check without emitting files with `yarn check`.
- The `clean` script uses `rm -rf`, which is suitable for Unix-like shells. On Windows, run an equivalent cleanup command or replace it with a cross-platform tool if needed.
