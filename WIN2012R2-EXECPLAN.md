# ExecPlan: Windows Server 2012 R2 compatibility build

Goal: keep the supported Windows release unchanged and add a separate x64 build for Windows Server 2012 R2.

Current behavior: releases publish one Windows x64 binary built for the current Windows MSVC target. The Windows installer downloads that binary from the upstream project. The app's Windows install path uses Task Scheduler and does not require Docker.

Improvement: build a separate Windows 7-floor MSVC target, publish it as a release asset, and have the fork installer select it on Windows versions before Windows 10.

Files: `.github/workflows/ci.yml`, `.github/workflows/release.yml`, `scripts/install.ps1`, `scripts/Mypay-Setup.cmd`, `README.md`, `README.en.md`, `docs/installation.md`, and `docs/vi/installation.md`.

Check: GitHub Actions must compile the legacy target. Locally, run `cargo fmt --check`, PowerShell parsing, and workflow linting. Full Cargo tests are blocked until crates.io is reachable.

Must not change: payment matching, bank adapters, storage schema, API routes, normal Windows release asset, or Linux/macOS runtime behavior.

Rollback: revert the compatibility build and installer/docs changes as one pass.

Decisions:
- 2026-12-31: use `x86_64-win7-windows-msvc` with nightly `build-std`, because the current stable Windows target declares Windows Server 2016 as its minimum.
- 2026-12-31: keep the current Windows asset and add a separate legacy asset, so newer Windows users retain the tested release path.
- 2026-12-31: leave bank adapters untouched. This pass addresses OS build compatibility only.

Risk: the Rust Windows 7 target is Tier 3 and does not have the same project-level guarantees as higher-tier targets. Its target page notes that the maintainer tests it nightly on private infrastructure. Successful CI compilation does not prove runtime behavior on the user's Server 2012 R2 VPS.
