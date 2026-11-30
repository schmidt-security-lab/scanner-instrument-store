# Trivy lab pipeline

The Trivy Security Scan workflow runs for pull requests targeting main, pushes to main, and manual dispatch after the workflow is merged. It does not push the Docker image to a registry or deploy the application.

- Repository dependency analysis calls the public central security-workflows repository at a pinned commit.
- The image job builds the Dockerfile, starts the application on runner loopback, checks the product API, then removes the test container.
- Trivy checks the image for OS/library vulnerabilities, supported misconfigurations, secrets, and license metadata. License records alone do not indicate a compliance violation.
- JSON, SARIF, and a CycloneDX SBOM are retained in the trivy-image-reports artifact for 14 days. The central job also retains its dependency SARIF report.
- In this Actions-only demonstration, dependency and image SARIF reports remain downloadable artifacts but are not uploaded to Code Scanning. Existing dashboard alerts are not deleted.
- A separate read-only-permission job generates an isolated lodash 4.17.20 lockfile on the runner, scans its metadata, and displays vulnerability details on the Actions summary and in the trivy-actions-only-demo artifact. It does not add the dependency to the Java application or execute its code.
- After successful scans on a same-repository pull request, GitHub Actions creates or updates one bot comment containing actual image/dependency counts and a separately labeled demonstration table. Only the publishing job has pull-requests write permission; it downloads reports without checking out or executing application code. Fork and Dependabot PRs keep the read-only reporting path and skip the comment job.
- Trivy execution and these reports do not require GHAS. Publishing SARIF into Code Scanning is a separate feature with repository eligibility requirements. This public-repository demo does not disable GitHub's security services or emulate a private repository without Code Security.
- Container image artifact URIs are percent-encoded in SARIF so the image tag colon is not interpreted as a URI scheme by GitHub. These locations identify image contents, not necessarily source files in the repository; the JSON report retains original targets.

Vulnerability findings do not fail these scans (exit code zero). Build, scanner, upload, and infrastructure errors can still fail a job. Existing repository rules are unchanged.

The Docker image runs as a non-root user with an in-memory database. Container binding is overridden to 0.0.0.0 inside the container; the smoke test exposes it only on host loopback. This lab Docker build skips Maven tests; the existing Build and test workflow remains responsible for tests.

SBOM generation does not automatically send data to Dependency-Track. Coverage depends on supported package formats and available metadata. No DAST is performed by this workflow.
