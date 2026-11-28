# frozen_string_literal: true

require "support/patch_changelog"
require "support/step_environment"

module PatchRepository
  # acme/invoice once 1.0.0 is out and trunk has moved on: the fix to
  # `invoice void` landed on trunk, and its cherry-pick on `release/1.0` is
  # tagged v1.0.1.
  RELEASED = "1a0b0c0#{'0' * 33}".freeze
  TAGGED = StepEnvironment::SHA
  BRANCH = "release/1.0"

  # The state of a FakeGitHub for acme/invoice.
  HELD = { trunk: [RELEASED, "7c1e5ab#{'0' * 33}"], branches: { BRANCH => [RELEASED, TAGGED] },
           tags: { "v1.0.0" => RELEASED, "v1.0.1" => TAGGED }, releases: ["v1.0.0"],
           files: { ["CHANGELOG.md", RELEASED] => PatchChangelog::RELEASED,
                    ["CHANGELOG.md", TAGGED] => PatchChangelog::TAGGED } }.freeze
end
