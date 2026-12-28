# frozen_string_literal: true

require "test_helper"
require "support/release_command_test_case"

class ReleaseCommandAfterStableTest < ReleaseCommandTestCase
  TAG = { "GITHUB_REF" => "refs/tags/v1.0.0", "GITHUB_REF_TYPE" => "tag", "GITHUB_REF_NAME" => "v1.0.0",
          "GITHUB_SHA" => PREPARED }.freeze
  FIRST = "## [Unreleased]\n\n## [1.0.0] - 2027-01-15\n\n### Changed\n\n- It is stable.\n"
  # The changelog of a commit that landed while 1.0.0 waited for its tag.
  WAITING = FIRST.sub("## [Unreleased]\n", "## [Unreleased]\n\n### Fixed\n\n- X.\n").freeze

  def test_starts_a_run_for_what_waited_for_the_first_stable_release
    tagged(trunk: [RELEASED, PREPARED, LATER])

    assert_equal ["v1.0.0"], github.published.map(&:tag)
    assert_equal ["trunk"], started
  end

  def test_starts_no_run_when_nothing_was_pushed_since
    tagged(trunk: [RELEASED, PREPARED])

    assert_empty started
  end

  def test_starts_no_run_while_the_first_stable_release_isnt_out
    tagged(trunk: [RELEASED, PREPARED, LATER], jobs: [Cutter::Job.new(1, "test", "failure"), PASSED.last])

    assert_empty started
  end

  private

  def tagged(**state)
    held(tags: { "v0.3.2" => RELEASED, "v1.0.0" => PREPARED }, tag_commits: { "v1.0.0" => PREPARED },
         files: { ["CHANGELOG.md", PREPARED] => FIRST, ["CHANGELOG.md", LATER] => WAITING }, **state)
    release(TAG, note: nil)
  end
end
