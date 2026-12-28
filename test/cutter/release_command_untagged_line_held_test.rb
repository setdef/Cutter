# frozen_string_literal: true

require "test_helper"
require "support/patched_line"
require "support/untagged_test_case"

class ReleaseCommandUntaggedLineHeldTest < UntaggedTestCase
  def test_releases_nothing_once_the_line_reverted_the_change
    run_line(**PatchedLine::HELD, messages: { PatchedLine::AFTER => RevertedTrunk.reverting(SHA) })

    assert_empty github.created
    assert_includes annotations, "9d8e7f6 on release/1.0 reverts 4f2a9c1"
  end

  def test_releases_nothing_once_the_line_turned_releases_off
    run_line(**PatchedLine.off_at(PatchedLine::AFTER))

    assert_empty github.created
    assert_includes annotations, "release-without-tag is false in .config/cutter.yml at 9d8e7f6, the tip of release/1.0"
  end

  def test_releases_while_only_trunk_turned_them_off
    run_line(**PatchedLine.off_at(PatchedLine::ON_TRUNK))

    assert_equal ["v1.0.1"], github.published.map(&:tag)
  end

  private

  def run_line(**state)
    @github = FakeGitHub.new(jobs: PASSED, **state)
    run_untagged({ "GITHUB_REF_NAME" => PatchedLine::NAME }, record: { tags: ["v1.0.1"] })
  end
end
