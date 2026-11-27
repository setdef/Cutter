# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- The release workflow, `release.yml`, which the last job of a project's CI workflow calls. For a version tag, it releases what that CI run built and tested, with notes from the project's changelog, and dates the release in the changelog afterward. For a branch, it shows the version the commit would release as.
- The build cop, `build-cop.yml`, which runs a red CI run's failed jobs again, finds the commit that broke the branch, and reverts it.

[Unreleased]: https://github.com/setdef/Cutter/commits/trunk
