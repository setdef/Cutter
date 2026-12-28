# frozen_string_literal: true

require "test_helper"
require "support/cut_run_test_case"
require "support/reverted_trunk"

class CutCommandNoneTest < CutRunTestCase
  EMPTY = { "commit" => "", "version" => "", "tag" => "", "versions" => "{}" }.freeze

  def test_gives_no_commit_when_nothing_is_new
    hold({ "CHANGELOG.md" => InvoiceChangelog::RELEASED })
    cut

    assert_equal [EMPTY, { "tags" => [], "cut" => nil }], [ran.outputs, ran.recorded]
    assert_equal "4f2a9c1 has nothing to release, so there is nothing to build.\n", ran.summary
  end

  def test_gives_no_commit_for_a_published_release
    hold(tags: { **HELD.fetch(:tags), "v0.4.0" => SHA }, releases: %w[v0.3.2 v0.4.0])
    cut

    assert_equal [[], EMPTY], [written, ran.outputs]
  end

  def test_gives_no_commit_once_a_later_one_reverts_a_change
    hold(**RevertedTrunk::HELD.except(:files, :tags))
    cut

    assert_equal [[], EMPTY], [written, ran.outputs]
    assert_includes ran.summary, "reverts"
  end

  def test_gives_no_commit_on_a_branch_that_cutter_previews_nothing_on
    cut("feature")

    assert_equal [[], EMPTY, { "tags" => [], "cut" => nil }], [written, ran.outputs, ran.recorded]
  end
end
