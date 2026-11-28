# Security

We take the security of cui-py seriously.

## Reporting a vulnerability

Please report vulnerabilities via GitHub's private vulnerability reporting
(Repository → Security → Report a vulnerability). Do not file a public issue
for security problems.

- **Response target**: 14 days
- **Out of scope**: upstream CUI memory issues — report those in
  https://github.com/yappologistic/CUI instead

## Supported platforms

| Version | Security updates |
|---------|------------------|
| 1.x (latest minor) | yes |

## Sandboxing note

cui-py binds a C library that draws to your display. Treat untrusted content
passed to text widgets as potentially unsafe: CUI performs UTF-8 text layout
with embedded fonts, and malformed or hostile strings have not been fuzzed
here or upstream. If you render untrusted text, keep the app off a critical
display or sanitize first.