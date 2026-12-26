# Security policy

## Report a vulnerability privately

Report a vulnerability in Cutter through GitHub's private vulnerability reporting, never on [the forum](https://forum.setdef.com/c/cutter), in an email thread, or anywhere else others can read it:

1. Open [the repository's Security tab](https://github.com/setdef/Cutter/security) and choose **Report a vulnerability**, or go straight to [a new private advisory](https://github.com/setdef/Cutter/security/advisories/new).
2. Fill in the form. Only the project's maintainers can see what you send.

If you aren't sure that a problem is a vulnerability, report it privately anyway. Cutter's workflows run with write access in the repositories that call them, so a fault that lets a run push, tag, release, or read what it shouldn't is a vulnerability.

## What to include

- The Cutter release, or the commit SHA, that your workflow pins.
- The calling workflow, with any secrets and private names left out.
- The run's ID or link, if the repository is public, and what happened.

## Which versions get fixes

Your workflows run the release or commit of Cutter they pin, so a fix reaches you only when you change the pin. A fix ships in a new release, and [CHANGELOG.md](CHANGELOG.md) says which. Pin [the latest release](https://github.com/setdef/Cutter/releases/latest): [Pinning Cutter](docs/reference/README.md#pinning-cutter).
