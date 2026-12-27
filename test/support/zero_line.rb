# frozen_string_literal: true

require "support/billing_repository"
require "support/patch_changelog"
require "support/step_environment"

# A project before 1.0.0 whose trunk is past 0.11: the run's commit is on the
# release branch of `minor`, after v0.11.1, and its changelog lists `entries`
# besides what v0.11.1 listed. GitHub has a release of each version of
# `released`, and each tag starts with `prefix`.
ZeroLine = Data.define(:minor, :prefix, :changelog, :entries, :released) do
  def initialize(minor: "0.11", prefix: "", changelog: "CHANGELOG.md", entries: "### Fixed\n\n#{PatchChangelog::VOID}\n",
                 released: %w[0.11.0 0.11.1 0.12.0])
    super
  end

  def self.package = new(prefix: "invoice/", changelog: BillingRepository::INVOICE)

  def branch = "#{prefix}release/#{minor}"

  def variables = { "GITHUB_REF_NAME" => branch, "CUTTER_PACKAGES" => packages }

  def recorded(name)
    # What the version workflow records of a build as `name`.
    { tags: [name], packages: }
  end

  def held
    # What a FakeGitHub holds once 0.12.0 is out.
    first, second, third = tags.values
    { trunk: [first, second, third], branches: { branch => [first, second, StepEnvironment::SHA] }, tags:,
      releases: released.map { tag(it) }, files: }
  end

  def shared
    # The same where trunk has the run's commit too, before 0.12.0 is out.
    held.merge(trunk: held.fetch(:branches).fetch(branch), tags: tags.except(tag("0.12.0")))
  end

  def tag(version) = "#{prefix}v#{version}"

  private

  def packages = prefix.empty? ? "" : BillingRepository::PACKAGES

  def tags = %w[0.11.0 0.11.1 0.12.0].to_h { [tag(it), it.delete(".").ljust(40, "a")] }

  def files
    { [changelog, tags.fetch(tag("0.11.1"))] => listing(""), [changelog, StepEnvironment::SHA] => listing(entries) }
  end

  def listing(added)
    "## [Unreleased]\n\n#{added}\n### Added\n\n- `invoice export` writes a CSV file.\n\n## [0.11.0] - 2026-11-01\n"
  end
end
