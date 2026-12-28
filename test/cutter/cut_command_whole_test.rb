# frozen_string_literal: true

require "test_helper"
require "support/cut_run_test_case"

class CutCommandWholeTest < CutRunTestCase
  def test_gives_a_tags_commit_and_version
    cut("v0.4.0", "GITHUB_REF_TYPE" => "tag")

    assert_equal [[], SHA, "0.4.0"], [written, *ran.outputs.values_at("commit", "version")]
  end

  def test_gives_no_commit_for_a_tag_of_no_version
    cut("v0.4", "GITHUB_REF_TYPE" => "tag")

    assert_equal ["", { "tags" => [] }], [ran.commit, ran.recorded]
  end

  def test_leaves_the_version_commit_to_the_release_job_of_a_project_that_pushes_its_tags
    hold({ ".config/cutter.yml" => "release-without-tag: false\n#{SETTINGS}" })
    cut

    assert_equal [[], SHA, { "tags" => ["v0.4.0"] }], [written, ran.commit, ran.recorded]
  end

  def test_gives_no_commit_in_a_run_for_a_pull_request
    cut("7/merge", "GITHUB_EVENT_NAME" => "pull_request")

    assert_equal [0, ""], [ran.status, ran.commit]
  end

  def test_stops_at_settings_it_cant_use
    hold({ ".config/cutter.yml" => "title: [1]\n" })
    cut

    assert_equal 1, ran.status
  end
end
