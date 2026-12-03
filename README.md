# MarketIQ Automobile Analysis

SAS programs for automobile market analysis and MSRP prediction. The project uses SAS Viya CAS tables and the built-in `SASHELP.CARS` sample dataset.

## CI/CD

The GitHub Actions workflow at `.github/workflows/ci-cd.yml`:

- Runs for pull requests into `main` and pushes to `main`.
- Checks that SAS programs are present, nonempty, and valid UTF-8, and that this README exists.
- Packages the SAS programs, this README, and `MarketIQ_ss.pdf` (when present) as a ZIP artifact.
- Uploads the ZIP as a workflow artifact for 30 days.
- Publishes the ZIP as a GitHub Release when a version tag such as `v1.0.0` is pushed.

To publish a release, push a version tag after merging the desired changes into `main`:

```bash
git tag v1.0.0
git push origin v1.0.0
```

## Pipeline scope

The workflow checks project packaging and basic source-file integrity. It does not compile or execute SAS programs, because GitHub-hosted runners do not include a SAS runtime. It also does not deploy to a SAS Viya environment. Running or deploying the programs requires an available SAS Viya environment and a separately configured, secure authentication method.

## Running in SAS Viya

The programs expect a CAS session and CAS tables in the configured CAS library. Review the CAS library and session references in the `.sas` files for your environment before running them. Start with `00_Setup_Storage.sas` or `Session_Setup.sas`, then follow the numbered analysis and modeling programs.
