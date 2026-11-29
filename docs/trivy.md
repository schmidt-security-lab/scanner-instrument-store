# Trivy lab pipeline

The Trivy Security Scan workflow runs for pull requests targeting main, pushes to main, and manual dispatch after the workflow is merged. It does not push the Docker image to a registry or deploy the application.

- Repository dependency analysis calls the public central security-workflows repository at a pinned commit.
- The image job builds the Dockerfile, starts the application on runner loopback, checks the product API, then removes the test container.
- Trivy checks the image for OS/library vulnerabilities, supported misconfigurations, secrets, and license metadata. License records alone do not indicate a compliance violation.
- JSON, SARIF, and a CycloneDX SBOM are retained in the trivy-image-reports artifact for 14 days. The central job also retains its dependency SARIF report.
- SARIF findings are published to Security and quality > Code scanning with separate dependency and image categories. PR-only findings may require selecting the PR reference rather than the default branch.
- Container image artifact URIs are percent-encoded in SARIF so the image tag colon is not interpreted as a URI scheme by GitHub. These locations identify image contents, not necessarily source files in the repository; the JSON report retains original targets.

Vulnerability findings do not fail these scans (exit code zero). Build, scanner, upload, and infrastructure errors can still fail a job. Existing repository rules are unchanged.

The Docker image runs as a non-root user with an in-memory database. Container binding is overridden to 0.0.0.0 inside the container; the smoke test exposes it only on host loopback. This lab Docker build skips Maven tests; the existing Build and test workflow remains responsible for tests.

SBOM generation does not automatically send data to Dependency-Track. Coverage depends on supported package formats and available metadata. No DAST is performed by this workflow.
