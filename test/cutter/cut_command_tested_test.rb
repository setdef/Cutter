# frozen_string_literal: true

require "test_helper"
require "support/cut_run_test_case"

class CutCommandTestedTest < CutRunTestCase
  TESTED = "tag-tested-commits-only: true\n#{SETTINGS}".freeze

  def test_gives_no_commit_while_the_files_state_the_version_before
    hold({ ".config/cutter.yml" => TESTED })
    cut

    assert_equal [[], "", { "tags" => [], "cut" => nil }], [written, ran.commit, ran.recorded]
    assert_includes ran.summary, "The version files at 4f2a9c1 don't all state v0.4.0, and tag-tested-commits-only " \
                                 "is true, so the run of a later commit that states it builds and releases it.\n"
  end

  def test_gives_the_runs_commit_once_its_files_state_the_version
    hold({ ".config/cutter.yml" => TESTED, GEM => ruby("0.4.0") })
    cut

    assert_equal [[], SHA, "0.4.0"], [written, *ran.outputs.values_at("commit", "version")]
    assert_equal({ "tags" => ["v0.4.0"], "cut" => SHA }, ran.recorded)
  end

  def test_cuts_a_version_for_a_trial
    hold({ ".config/cutter.yml" => TESTED })
    cut("bisect/#{SHA}")

    assert_equal [CUT, "0.4.0"], ran.outputs.values_at("commit", "version")
  end
end
