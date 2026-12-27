# frozen_string_literal: true

require "support/billing_repository"
require "support/patch_changelog"
require "support/step_environment"
require "support/zero_past"

# A project before 1.0.0 whose trunk is past the line: the run's commit is on
# the release branch of `minor`, after the newest version of the line in
# `past`, and its changelog lists `entries` besides what that version listed.
# Each tag starts with `prefix`.
ZeroLine = Data.define(:minor, :prefix, :changelog, :entries, :past) do
  def initialize(minor: "0.11", prefix: "", changelog: "CHANGELOG.md",
                 entries: "### Fixed\n\n#{PatchChangelog::VOID}\n", past: ZeroPast.new)
    super
  end

  def self.package = new(prefix: "invoice/", changelog: BillingRepository::INVOICE)

  def branch = "#{prefix}release/#{minor}"

  def packages = prefix.empty? ? "" : BillingRepository::PACKAGES

  def held
    # What a FakeGitHub holds once trunk's version is out.
    commits = tags.values
    { trunk: commits, branches: { branch => [*commits.take(2), StepEnvironment::SHA] }, tags:,
      releases: past.released.map { tag(it) }, files: }
  end

  def shared
    # The same where trunk has the run's commit too, before its version is out.
    held.merge(trunk: held.fetch(:branches).fetch(branch), tags: tags.take(2).to_h)
  end

  private

  def tag(version) = "#{prefix}v#{version}"

  def tags = past.commits.transform_keys { tag(it) }

  def files = past.changelogs(entries).transform_keys { [changelog, it] }
end
