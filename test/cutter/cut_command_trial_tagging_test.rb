# frozen_string_literal: true

require "test_helper"
require "support/cut_run_test_case"

class CutCommandTrialTaggingTest < CutRunTestCase
  def test_cuts_a_version_for_a_trial_in_a_project_that_pushes_its_tags
    hold({ ".config/cutter.yml" => "release-without-tag: false\n#{SETTINGS}" })
    cut("bisect/#{SHA}")

    assert_equal [CUT, "0.4.0"], ran.outputs.values_at("commit", "version")
  end
end
