# frozen_string_literal: true

require "test_helper"
require "cutter/recorded_release"

class RecordedReleaseTest < Minitest::Test
  BRANCH_RUN = { "GITHUB_REF_TYPE" => "branch", "CUTTER_RECORD_TAG" => "invoice/v0.4.0 receipt/v1.3.0" }.freeze

  def test_gives_a_run_for_a_branch_the_variables_of_each_tag_it_hands_on
    tags = Cutter::RecordedRelease.each(BRANCH_RUN).map { it.fetch("CUTTER_RECORD_TAG") }

    assert_equal %w[invoice/v0.4.0 receipt/v1.3.0], tags
  end

  def test_gives_a_run_for_a_tag_its_own_variables
    env = { "GITHUB_REF_TYPE" => "tag", "GITHUB_REF_NAME" => "v0.4.0" }

    assert_equal [env], Cutter::RecordedRelease.each(env)
  end

  def test_gives_a_run_for_a_branch_that_hands_on_no_tag_nothing_to_record
    assert_empty Cutter::RecordedRelease.each(BRANCH_RUN.merge("CUTTER_RECORD_TAG" => ""))
  end
end
