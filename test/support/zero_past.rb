# frozen_string_literal: true

require "support/step_environment"

# What a line below 1.0.0 comes after: the version before its newest one, its
# newest one, and trunk's, which are `versions`, what the newest one listed,
# and the versions that GitHub has a release of.
ZeroPast = Data.define(:versions, :listed, :released) do
  def initialize(versions: %w[0.11.0 0.11.1 0.12.0], listed: "### Added\n\n- `invoice export` writes a CSV file.\n",
                 released: versions)
    super
  end

  def self.refused(versions, listed)
    # The newest version of the line listed what it couldn't have, so its run
    # refused it, and GitHub has releases of the others alone.
    new(versions:, listed:, released: versions.values_at(0, 2))
  end

  def self.broken
    # 0.11.0 took something away, and its release is gone, so what is new
    # since the newest release before it, 0.10.3, calls for 0.12.0.
    new(versions: %w[0.10.3 0.11.0 0.12.0], listed: "### Removed\n\n- `invoice void`.\n", released: %w[0.10.3 0.12.0])
  end

  def commits = versions.to_h { [it, it.delete(".").ljust(40, "a")] }

  def changelogs(added)
    # The changelog at the line's newest version, and at the run's commit.
    { commits.values.fetch(1) => listing(""), StepEnvironment::SHA => listing(added) }
  end

  private

  def listing(added) = "## [Unreleased]\n\n#{added}\n#{listed}\n## [#{versions.first}] - 2026-11-01\n"
end
