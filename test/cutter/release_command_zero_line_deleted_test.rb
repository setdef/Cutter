# frozen_string_literal: true

require "test_helper"
require "support/zero_line_test_case"

class ReleaseCommandZeroLineDeletedTest < ZeroLineTestCase
  def initialize(name)
    super
    @line = ZeroLine.new(past: ZeroPast.broken)
  end

  def test_releases_the_patch_after_a_tag_whose_release_was_deleted
    @line = ZeroLine.new(past: ZeroPast.new(released: %w[0.11.0 0.12.0]))
    run_line("v0.11.2")

    assert_published("v0.11.2")
  end

  def test_releases_the_patch_after_a_breaking_version_whose_release_was_deleted
    run_line("v0.11.1")

    assert_published("v0.11.1")
  end

  def test_releases_that_patch_from_a_tag_a_person_pushed
    run_persons_tag("v0.11.1", @line.held)

    assert_published("v0.11.1")
  end

  def test_releases_that_patch_from_a_tag_on_a_commit_that_trunk_has_too
    run_persons_tag("v0.11.1", @line.shared)

    assert_published("v0.11.1")
  end

  def test_releases_no_breaking_change_after_it
    @line = @line.with(entries: "### Removed\n\n- `invoice total`.\n")
    run_line("v0.12.0", tags: @line.shared.fetch(:tags))

    assert_equal [[], "4f2a9c1 can't release as v0.12.0: it is on no branch Cutter releases from.\n"],
                 [github.created, summary]
  end

  private

  def assert_published(tag) = assert_equal([tag], github.published.map(&:tag))
end
