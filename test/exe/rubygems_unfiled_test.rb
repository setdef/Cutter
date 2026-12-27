# frozen_string_literal: true

require "test_helper"
require "support/rubygems_run"

class RubyGemsUnfiledTest < Minitest::Test
  # With no URL to ask for the ID token at, the gem isn't pushed, and the
  # stand-in answers 404 to every request about issues.
  RUNS = %w[branch tag].to_h do |ref_type|
    [ref_type, RubyGemsRun.run(RubyGemsRun::RELEASES,
                               { "ACTIONS_ID_TOKEN_REQUEST_URL" => "", "CUTTER_ISSUES" => "true",
                                 "GITHUB_REF_TYPE" => ref_type })]
  end.freeze

  def test_fails_a_run_for_a_tag_alone_for_an_issue_it_cant_file
    assert_equal({ "branch" => 0, "tag" => 1 }, RUNS.transform_values(&:status))
  end

  def test_warns_in_a_run_for_a_branch
    assert_match(/^::warning::.*Cutter can't file an issue for what this run left undone/, RUNS.fetch("branch").out)
  end
end
