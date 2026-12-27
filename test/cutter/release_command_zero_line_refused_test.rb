# frozen_string_literal: true

require "test_helper"
require "support/zero_line_test_case"

class ReleaseCommandZeroLineRefusedTest < ZeroLineTestCase
  REMOVED = "### Removed\n\n- `invoice void`.\n"

  def initialize(name)
    super
    # The run for v0.11.1 refused it, so GitHub has no release of it.
    @line = ZeroLine.new(past: ZeroPast.refused(%w[0.11.0 0.11.1 0.12.0], REMOVED))
  end

  def test_releases_nothing_while_a_patchs_tag_listed_a_breaking_change
    run_line("v0.11.2")

    assert_released_nothing("v0.12.0")
  end

  def test_releases_nothing_while_a_patchs_tag_from_1_0_0_on_listed_an_addition
    past = ZeroPast.refused(%w[1.0.0 1.0.1 1.1.0], "### Added\n\n- `invoice import` reads a file.\n")
    @line = ZeroLine.new(minor: "1.0", past:)
    run_line("v1.0.2")

    assert_released_nothing("v1.1.0")
  end

  def test_releases_nothing_after_a_second_tag_that_listed_the_breaking_change
    past = ZeroPast.new(versions: %w[0.11.0 0.11.1 0.11.2], listed: REMOVED, released: %w[0.11.0])
    run_line_after_both(past, "v0.11.3")

    assert_equal [[], "4f2a9c1 can't release as v0.12.0: it is on no branch Cutter releases from.\n"],
                 [github.created, summary]
  end

  def test_refuses_a_persons_tag_of_the_next_patch_too
    run_persons_tag("v0.11.2", @line.held)

    assert_empty github.published
    assert_includes summary, "CHANGELOG.md at 4f2a9c1 calls for 0.12.0, not 0.11.2"
  end

  private

  def run_line_after_both(past, tag)
    # A run of a line whose history holds each of the past's three commits,
    # the newest of which lists what the one before it did.
    @line = ZeroLine.new(past:)
    commits = past.commits.values
    second = { ["CHANGELOG.md", commits.fetch(2)] => past.changelogs("").fetch(SHA) }
    run_line(tag, files: @line.held.fetch(:files).merge(second), trunk: commits.take(1),
                  branches: { @line.branch => [*commits, SHA] })
  end

  def assert_released_nothing(tag)
    # Trunk has that version already.
    assert_equal [[], "4f2a9c1 can't release as #{tag}: the tag #{tag} exists already.\n"],
                 [github.created, summary]
  end
end
