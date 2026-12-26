# frozen_string_literal: true

require "test_helper"
require "cutter/uncut_line"
require "support/carrier_test_case"

class CarrierUncutTest < CarrierTestCase
  # A line with no branch, whose newest tag is v1.0.3.
  UNCUT = Cutter::UncutLine.new("release/1.0", Cutter::Tagged.new(Cutter::Tag.new("v1.0.3"), TIP),
                                Cutter::Version::STABLE, Cutter::Fix::KINDS.values)

  def test_says_it_cut_the_branch_from_the_tag_with_the_fixes_it_carried
    assert_equal ["", "Cut release/1.0 from v1.0.3 with 1111111 carried onto it in ccccccc, and started ci.yml " \
                      "there.\n"], said(:passed, UNCUT)
  end

  def test_leaves_out_a_fix_that_a_cherry_picked_commit_of_the_tag_names
    hold(commits: { TIP => [PICK] })
    clone_with(fixes: [ROUNDS, DUE])

    said(:passed, UNCUT)

    assert_equal [DUE.sha], clones.clone.carried
  end

  def test_cuts_the_branch_with_the_runs_token_and_starts_ci_there
    said(:passed, UNCUT)

    assert_equal [[:run], [FakeLines::Started.new("ci.yml", "release/1.0")]], [clones.clone.pushes, github.requests]
  end

  def test_cuts_nothing_without_an_app_where_the_tags_workflow_files_differ
    hold(differing: true)
    clone_with(fixes: [ROUNDS], push: :workflows)

    assert_match(/workflow files there differ .* so Cutter carried nothing/, said(:passed, UNCUT).first)
    assert_equal [:run], clones.clone.pushes
  end

  def test_says_it_cut_the_branch_with_the_apps_token_and_starts_nothing
    hold(differing: true, apps: [:app])
    clone_with(fixes: [ROUNDS], push: :workflows)

    assert_equal ["", "Cut release/1.0 from v1.0.3 with 1111111 carried onto it in ccccccc.\n"], said(:passed, UNCUT)
    assert_equal %i[run app], clones.clone.pushes
  end
end
