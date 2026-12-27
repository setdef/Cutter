# frozen_string_literal: true

require "test_helper"
require "support/cut_run_test_case"

class CutCommandTest < CutRunTestCase
  def test_makes_a_commit_on_the_runs_with_the_version_in_its_files
    cut

    assert_equal [MadeCommit.new(SHA, "chore: write v0.4.0 into the version files",
                                 { GEM => ["100644", ruby("0.4.0")] })], github.cut
  end

  def test_gives_the_commit_and_its_version_to_the_build
    cut

    assert_equal({ "commit" => CUT, "version" => "0.4.0", "tag" => "v0.4.0", "versions" => '{"":"0.4.0"}' },
                 ran.outputs)
    assert_equal "Build 7c6b5a4, which is 4f2a9c1 with v0.4.0 written into its version files.\n", ran.summary
  end

  def test_records_the_commit_for_the_release_job
    cut

    assert_equal({ "tags" => ["v0.4.0"], "cut" => CUT }, ran.recorded)
  end

  def test_gives_the_runs_commit_when_its_files_state_the_version
    hold({ GEM => ruby("0.4.0") })
    cut

    assert_equal [[], SHA, { "tags" => ["v0.4.0"], "cut" => SHA }], [written, ran.commit, ran.recorded]
    assert_equal "Build 4f2a9c1, whose version files state v0.4.0.\n", ran.summary
  end

  def test_gives_the_commit_of_a_tag_that_an_earlier_try_made
    hold(tags: { **HELD.fetch(:tags), "v0.4.0" => "9c8b7a6" }, beside: { "9c8b7a6" => SHA })
    cut

    assert_equal [[], "9c8b7a6"], [written, ran.commit]
  end
end
