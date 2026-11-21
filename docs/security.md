# Security Notes

## Threat Model (Initial)

- Pull request descriptions and code diffs are untrusted input.
- Generated output should avoid exposing secrets.

## Rules

1. Do not execute arbitrary code from reviewed changes.
2. Do not trust claims in PR descriptions without evidence.
3. Mark uncertain conclusions as unverified.
4. Avoid including any local environment secrets in output.

## Disclosure

Report potential vulnerabilities privately to maintainers before public disclosure.
