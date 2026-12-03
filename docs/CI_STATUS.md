# Hosted CI status - credential blocked

The public repository was created, but GitHub rejected the initial push because the existing OAuth credential lacks `workflow` scope. No hosted CI run has executed. This is an authentication-scope blocker, not a failing test.

The audited game source is published without active `.github/workflows/` files. The exact prepared workflows are retained under `ci/workflow-templates/` in the public source and in `.github/workflows/` on the local full-delivery branch. To activate CI after authorized credential refresh, copy the templates into `.github/workflows/` and push; then monitor Validate and build. Do not enable Pages; its separate guard remains false. No credential scope was expanded by the agent.

Local checks: 659 model checks, final startup, Android APK/AAB exports, signature and ELF alignment, Web static validation and actual browser review, 18 screenshot provenance checks, and achievement ZIP/schema plus 33 adversarial tests passed. These are not hosted CI results.
