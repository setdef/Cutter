# frozen_string_literal: true

require "test_helper"
require "support/zero_line_test_case"

class ReleaseCommandZeroLineBarredTest < ZeroLineTestCase
  BREAKING = ZeroLine.new(entries: "### Removed\n\n- `invoice void`.\n")

  def initialize(name)
    super
    @line = BREAKING
  end

  def test_releases_no_minor_version_from_a_0_11_line
    run_line("v0.12.0", tags: BREAKING.shared.fetch(:tags))

    assert_released_nothing("4f2a9c1 can't release as v0.12.0: it is on no branch Cutter releases from.\n")
  end

  def test_releases_no_minor_version_from_a_commit_that_trunk_has_too
    run_line("v0.12.0", **BREAKING.shared)

    assert_released_nothing("4f2a9c1 can't release as v0.12.0: a run for release/0.11 releases only patches of 0.11.\n")
  end

  def test_releases_no_patch_of_another_line_from_a_commit_that_trunk_has_too
    @line = ZeroLine.new(minor: "0.10")
    run_line("v0.11.2", **@line.shared)

    assert_released_nothing("4f2a9c1 can't release as v0.11.2: a run for release/0.10 releases only patches of 0.10.\n")
  end

  def test_names_a_release_that_is_out_already_as_that_of_its_commit
    shared = BREAKING.shared
    run_line("v0.12.0", **shared, tags: { **shared.fetch(:tags), "v0.12.0" => SHA })

    assert_empty github.created
    assert_includes summary, "4f2a9c1 would release as v0.12.0"
  end

  private

  def assert_released_nothing(said)
    assert_equal [[], said], [github.created, summary]
  end
end
