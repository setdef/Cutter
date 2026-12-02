# frozen_string_literal: true

require "support/patch_changelog"
require "support/step_environment"

module UnreleasableRepository
  RELEASED = "1a0b0c0#{'0' * 33}".freeze
  TAGGED = StepEnvironment::SHA
  PATCHED = "7c1e5ab#{'0' * 33}".freeze

  # acme/invoice after v1.0.0, whose fix was cherry-picked to release/1.0 and
  # released there as v1.0.1. The commit the run is for is on trunk alone,
  # with only the fix since v1.0.0.
  PATCH_RELEASED = {
    trunk: [RELEASED, TAGGED], branches: { "release/1.0" => [RELEASED, PATCHED] },
    tags: { "v1.0.0" => RELEASED, "v1.0.1" => PATCHED }, releases: %w[v1.0.0 v1.0.1],
    files: { ["CHANGELOG.md", RELEASED] => PatchChangelog::RELEASED,
             ["CHANGELOG.md", TAGGED] => PatchChangelog::TAGGED }
  }.freeze

  # acme/invoice after v1.0.0, with a new feature on release/1.0 alone.
  FEATURE_ON_BRANCH = {
    trunk: [RELEASED], branches: { "release/1.0" => [RELEASED, TAGGED] }, tags: { "v1.0.0" => RELEASED },
    releases: ["v1.0.0"],
    files: { ["CHANGELOG.md", RELEASED] => PatchChangelog::RELEASED,
             ["CHANGELOG.md", TAGGED] => "#{PatchChangelog::RELEASED}- `invoice import` reads a CSV file.\n" }
  }.freeze
end
