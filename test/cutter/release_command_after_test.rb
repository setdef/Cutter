# frozen_string_literal: true

require "test_helper"
require "support/release_command_test_case"

class ReleaseCommandAfterTest < ReleaseCommandTestCase
  FIX = "## [Unreleased]\n\n## [1.0.1] - 2026-11-20\n\n### Fixed\n\n- A crash on an empty invoice.\n"

  def test_moves_stable_from_1_0_0_on_whatever_is_on_it
    fix(trunk: [RELEASED, PREPARED], stable: LATER)
    release({}, note: { commit: PREPARED, tags: ["v1.0.1"] })

    assert_equal([["stable", PREPARED]], github.moved.map { [it.branch, it.commit] })
  end

  def test_moves_stable_with_the_apps_token_once_github_refused_the_runs
    fix(trunk: [RELEASED, PREPARED], stable: LATER, differing: true, app: true)
    release({}, note: { commit: PREPARED, tags: ["v1.0.1"] })

    assert_equal :app, github.moved.last.token
  end

  def test_leaves_stable_alone_before_one
    release

    assert_empty github.moved
  end

  def test_copies_the_dated_section_of_an_older_version_to_trunk
    fix(trunk: [RELEASED], branches: { "release/1.0" => [RELEASED, PREPARED] })
    release({ "GITHUB_REF_NAME" => "release/1.0" }, note: { commit: PREPARED, tags: ["v1.0.1"] })
    copied = scene.trunk.pushed.fetch(0).files.fetch("CHANGELOG.md")

    assert_equal ["## [1.0.1] - 2026-11-20\n", true],
                 [copied.lines.grep(/## \[1/).first, copied.include?("- `invoice export` writes a CSV file.")]
  end

  private

  def fix(**state)
    held(files: { ["CHANGELOG.md", PREPARED] => FIX }, tags: { "v1.0.0" => RELEASED }, releases: ["v1.0.0"], **state)
  end
end
