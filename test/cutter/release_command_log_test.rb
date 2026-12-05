# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"

class ReleaseCommandLogTest < CommandTestCase
  BRANCH = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk" }.freeze

  def test_logs_the_summary_line_of_a_run_for_a_branch
    run_with(BRANCH)

    assert_equal "#{LogLines::INPUTS_NOTICE}#{whole_summary}", out.string
  end

  def test_logs_the_summary_line_of_a_run_for_a_tag
    run_with

    assert_equal "#{LogLines::INPUTS_NOTICE}#{Cutter::Deprecations::INPUTS}\n" \
                 "Published the release v0.4.0 of #{SHA}.\n", out.string
  end

  def test_logs_the_notice_of_a_branch_it_previews_nothing_on
    run_with(BRANCH.merge("GITHUB_REF_NAME" => "feature"))

    assert_includes out.string.lines.map(&:chomp), summary.chomp
  end

  def test_logs_a_line_with_a_name_from_the_caller_between_a_pause_and_a_resume_of_workflow_commands
    run_with("CUTTER_CHANGELOG" => "::error::x.md")
    lines = out.string.lines(chomp: true)
    pause = lines.fetch(lines.index(summary.chomp) - 1)

    assert_match(/\A::stop-commands::\h{32}\z/, pause)
    assert_includes lines, "::#{pause.delete_prefix('::stop-commands::')}::"
  end
end
