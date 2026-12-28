# frozen_string_literal: true

require "test_helper"
require "support/release_command_test_case"

class ReleaseCommandTagTest < ReleaseCommandTestCase
  TAG = { "GITHUB_REF" => "refs/tags/v1.0.0", "GITHUB_REF_TYPE" => "tag", "GITHUB_REF_NAME" => "v1.0.0",
          "GITHUB_SHA" => PREPARED }.freeze
  FIRST = "## [Unreleased]\n\n## [1.0.0] - 2027-01-15\n\n### Changed\n\n- It is stable.\n"

  def test_releases_the_1_0_0_that_a_person_tagged
    first

    assert_equal 0, tagged
    assert_equal [[], [["v1.0.0", "### Changed\n\n- It is stable.\n"]]],
                 [created, github.published.map { [it.tag, it.page.notes] }]
  end

  def test_refuses_a_lightweight_tag
    first(lightweight_tags: ["v1.0.0"])

    assert_refused("v1.0.0 is a lightweight tag")
  end

  def test_refuses_a_tag_that_somebody_moved_since
    held(files: { ["CHANGELOG.md", PREPARED] => FIRST }, tags: { "v0.3.2" => RELEASED, "v1.0.0" => LATER },
         tag_commits: { "v1.0.0" => LATER })

    assert_refused("v1.0.0 now points at d00d1e5, not c0ffee0, which this run built")
  end

  def test_refuses_a_commit_that_is_not_on_trunk
    first(trunk: [RELEASED])

    assert_refused("which is on no branch Cutter releases from")
  end

  def test_refuses_a_commit_without_the_dated_heading
    first(files: { ["CHANGELOG.md", PREPARED] => InvoiceChangelog::TAGGED })

    assert_refused("has no ## [1.0.0] heading")
  end

  def test_refuses_a_commit_whose_files_state_another_version_number
    first(files: { ["CHANGELOG.md", PREPARED] => FIRST, ["lib/version.rb", RELEASED] => "VERSION = \"0.3.2\"\n",
                   ["lib/version.rb", PREPARED] => "VERSION = \"0.3.2\"\n" })

    assert_refused("lib/version.rb")
  end

  def test_leaves_any_other_tag_alone
    assert_equal 0, release({ **TAG, "GITHUB_REF_NAME" => "v0.9.0" }, note: nil)
    assert_nothing_out("Cutter doesn't release v0.9.0")
  end

  private

  def first(files: { ["CHANGELOG.md", PREPARED] => FIRST }, **state)
    held(files:, tags: { "v0.3.2" => RELEASED, "v1.0.0" => PREPARED },
         tag_commits: { "v1.0.0" => PREPARED }, **state)
  end

  def tagged = release(TAG, note: nil)

  def assert_refused(why)
    assert_equal 0, tagged
    assert_nothing_out(why)
    assert_equal ["Cutter can't finish the release of `v1.0.0`"], tracker.changes.map(&:title)
  end
end
