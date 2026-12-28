# frozen_string_literal: true

require "support/release_command_test_case"

class LineReleaseTestCase < ReleaseCommandTestCase
  # A run for release/1.0, in which prepare made the commit for v1.0.1.
  LINE = "## [Unreleased]\n\n## [1.0.1] - 2026-11-20\n\n### Fixed\n\n- A crash on an empty invoice.\n"

  private

  def copy(trunk, line = LINE)
    scene.trunk = trunk
    scene.tracker = FakeTracker.new
    held(files: { ["CHANGELOG.md", PREPARED] => line }, tags: { "v1.0.0" => RELEASED }, releases: ["v1.0.0"],
         trunk: [RELEASED], branches: { "release/1.0" => [RELEASED, PREPARED] })
    release({ "GITHUB_REF_NAME" => "release/1.0" }, note: { commit: PREPARED, tags: ["v1.0.1"] })
  end
end
