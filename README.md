# Stryder App

Stryder App is a learning project for building and operating an application
with DevSecOps controls applied from the start.

The repository contains the existing AWS exercise under `infra/` and the phased
Azure mini-lab under `terraform/azure/`. See [azure-minilab.md](azure-minilab.md)
for the Azure roadmap.

## Project status

The repository is being bootstrapped. Application code and automated controls
will be introduced in later phases.

## Development

See [CONTRIBUTING.md](CONTRIBUTING.md) for the development workflow and
repository conventions.

Install the local checks after cloning, then verify the repository:

```shell
make setup
make check
```

GitHub Actions runs the same checks on every pull request and push to `main`.
Commits and annotated tags are signed locally using SSH keys.

## DevSecOps roadmap

1. Bootstrap the repository structure.
2. Configure pre-commit checks.
3. Add GitHub Actions enforcement.
4. Configure signed commits.
5. Configure GitHub rulesets.
6. Add security scanning.
7. Test enforcement end to end.
8. Document developer onboarding.
