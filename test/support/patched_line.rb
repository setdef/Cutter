# frozen_string_literal: true

require "support/patch_changelog"
require "support/reverted_trunk"
require "support/step_environment"

module PatchedLine
  # acme/invoice once 1.0.0 is out and both branches have moved on: the run's
  # commit on release/1.0 fixes `invoice void`, which calls for v1.0.1, and
  # another commit follows it there.
  NAME = "release/1.0"
  STABLE = "1a0b0c0#{'0' * 33}".freeze
  ON_TRUNK = "7c1e5ab#{'0' * 33}".freeze
  AFTER = RevertedTrunk::REVERT

  # What a FakeGitHub holds of it.
  HELD = { trunk: [STABLE, ON_TRUNK], branches: { NAME => [STABLE, StepEnvironment::SHA, AFTER] },
           tags: { "v1.0.0" => STABLE }, releases: ["v1.0.0"], changed: { StepEnvironment::SHA => ["lib/invoice.rb"] },
           files: { ["CHANGELOG.md", STABLE] => PatchChangelog::RELEASED,
                    ["CHANGELOG.md", StepEnvironment::SHA] => PatchChangelog::TAGGED } }.freeze

  def self.off_at(commit)
    # The same once `commit` turned releases without a tag off.
    HELD.merge(files: HELD.fetch(:files).merge([".config/cutter.yml", commit] => "release-without-tag: false\n"))
  end
end
