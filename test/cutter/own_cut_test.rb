# frozen_string_literal: true

require "test_helper"
require "support/own_cut_test_case"

class OwnCutTest < OwnCutTestCase
  def test_makes_the_version_commit_on_the_runs_commit_and_tags_it
    run_own

    assert_equal [[SHA, SUBJECT, { GEM => ["100644", version("0.4.0")] }]],
                 [github.cut.map { [it.parent, it.message, it.files] }].flatten(1)
    assert_equal [FakeTags::Created.new("v0.4.0", CUT, :run)], github.created
  end

  def test_publishes_the_release_with_no_files_and_pushes_nothing
    status = run_own

    assert_equal [0, [["v0.4.0", {}]], []], [status, github.published.map { [it.tag, it.assets] }, checkout.pushed]
  end

  def test_hands_the_commit_to_later_jobs_and_to_the_record_step
    run_own

    assert_includes outputs, "record-commit=#{CUT}\n"
    assert_includes outputs, "commit=#{CUT}\nversion=0.4.0\ntag=v0.4.0\npublished=true\nrecord=true\n"
  end
end
