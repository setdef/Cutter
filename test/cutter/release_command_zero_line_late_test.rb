# frozen_string_literal: true

require "test_helper"
require "support/late_line"
require "support/untagged_test_case"

class ReleaseCommandZeroLineLateTest < UntaggedTestCase
  def test_releases_the_patch_after_a_deleted_version_whose_breaking_entry_was_under_a_dated_section
    run_line("v0.11.1", "v0.11.0" => LateLine::LAST)

    assert_equal(["v0.11.1"], github.published.map(&:tag))
  end

  def test_releases_nothing_while_such_an_entry_is_under_a_dated_section_of_a_patchs_tag
    run_line("v0.11.2", "v0.11.0" => LateLine::BEFORE, "v0.11.1" => LateLine::LAST)

    assert_empty github.published
  end

  private

  def run_line(tag, tags)
    @github = FakeGitHub.new(jobs: PASSED, **LateLine.new(tags).held)
    run_untagged({ "GITHUB_REF_NAME" => "release/0.11" }, record: { tags: [tag] })
  end
end
