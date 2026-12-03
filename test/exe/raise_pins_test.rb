# frozen_string_literal: true

require "test_helper"
require "support/child_ruby"
require "support/pinned_docs"

class RaisePinsTest < Minitest::Test
  include PinnedDocs

  SCRIPT = File.expand_path("../../bin/raise-pins", __dir__)
  # What the record step's environment holds for a record-command, whatever
  # the run is for.
  STEP = { "CUTTER_VERSION" => "0.3.0", "CUTTER_PREVIOUS_VERSION" => "0.2.0", "CUTTER_CHANGELOG" => "CHANGELOG.md",
           "CUTTER_PACKAGES" => "" }.freeze

  def test_raises_the_pins_to_the_commit_of_the_release_a_run_for_a_branch_records
    write("README.md", pin)

    assert_equal ["Raised the pins in README.md.\n", 0], record_for_branch(NEW_COMMIT).values_at(0, 2)
    assert_equal raised, read("README.md")
  end

  def test_raises_the_pins_to_the_commit_of_the_tag_a_run_for_a_tag_records
    write("docs/a.md", pin)
    record("GITHUB_REF_TYPE" => "tag", "GITHUB_REF_NAME" => "v0.3.0", "GITHUB_SHA" => NEW_COMMIT)

    assert_equal raised, read("docs/a.md")
  end

  def test_leaves_the_pins_of_a_page_that_is_ahead_of_the_release_alone
    write("README.md", pin(version: "0.4.0"))

    assert_equal ["", 0], record_for_branch(NEW_COMMIT).values_at(0, 2)
  end

  def test_fails_for_a_commit_that_is_not_a_full_sha
    write("README.md", pin)
    out, err, status = record_for_branch("4035b18")

    assert_equal [1, ""], [status, out]
    assert_includes err, "a commit is 40 lowercase hexadecimal digits"
    assert_equal pin, read("README.md")
  end

  private

  def record_for_branch(commit)
    record("GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk", "GITHUB_SHA" => OLD_COMMIT,
           "CUTTER_RECORD_TAG" => "v0.3.0", "CUTTER_RECORD_COMMIT" => commit)
  end

  def record(variables)
    out, err, status = Dir.chdir(root) { ChildRuby.capture(STEP.merge(variables), SCRIPT, stdin_data: "") }
    [out, err, status.exitstatus]
  end
end
