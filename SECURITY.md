# Security Policy

## Supported Versions

Only the latest version on the `main` branch is currently supported with security updates.

| Version | Supported |
| ------- | --------- |
| `main`  | Yes       |
| Older releases or commits | No |

## Reporting a Vulnerability

Please do not report security vulnerabilities through public GitHub issues or pull requests.

Report vulnerabilities privately by using [GitHub private vulnerability reporting](https://github.com/Apetree100122/aave-v3-variable-debt-tokens-module/security/advisories/new) for this repository.

Please include:

- A description of the vulnerability and its impact
- Steps to reproduce it
- The affected file, function, or deployment configuration
- Any proof-of-concept code or logs, with secrets removed
- Suggested remediation, if available

You should receive an acknowledgment as soon as practical. Please allow reasonable time for investigation and a fix before public disclosure.

## Security Guidance

- Keep Graph API keys confidential and never commit them to the repository.
- Use `.env.example` as a template; provide real credentials only through local environment variables or a secret manager.
- Pin and review subgraph deployment IDs and dependencies.
- Verify that API responses contain valid addresses and complete reserve data before using generated tags.
- Treat subgraph and gateway failures as unavailable data; do not publish partial results.
