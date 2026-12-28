# frozen_string_literal: true

require "test_helper"
require "support/cut_run_test_case"

class CutOverlapNextTest < CutRunTestCase
  # The run is for the commit that records v0.4.0, released from OTHERS_CUT, a
  # version commit on an older commit than the one before the run's, whose run
  # had cut v0.4.0 too and released nothing.
  OTHER = "5b0c1d2".ljust(40, "0").freeze
  OTHERS_CUT = "9c8b7a6".ljust(40, "0").freeze
  LEFT = "## [Unreleased]\n\n### Added\n\n- `invoice import` reads a CSV file.\n"

  def test_cuts_the_changes_that_the_other_release_lacks
    recorded(LEFT)
    cut

    assert_equal "v0.4.1", ran.outputs.fetch("tag")
    assert_equal ["chore: write v0.4.1 into the version files"], written.map(&:first)
  end

  def test_cuts_nothing_when_the_other_release_has_every_change
    recorded("## [Unreleased]\n")
    cut

    assert_equal ["", []], [ran.commit, written]
  end

  private

  def recorded(unreleased)
    text = "#{unreleased}#{InvoiceChangelog::RECORDED.delete_prefix("## [Unreleased]\n")}"
    files = { [".config/cutter.yml", SHA] => SETTINGS, [GEM, SHA] => ruby("0.4.0"), ["CHANGELOG.md", SHA] => text,
              ["CHANGELOG.md", OTHERS_CUT] => InvoiceChangelog::TAGGED }
    released = InvoiceRepository::RELEASED
    @github = FakeGitHub.new(files: HELD.fetch(:files).merge(files), trunk: [released, OTHER, "7" * 40, SHA],
                             tags: { "v0.3.2" => released, "v0.4.0" => OTHERS_CUT }, releases: %w[v0.3.2 v0.4.0],
                             beside: { OTHERS_CUT => OTHER })
  end
end
