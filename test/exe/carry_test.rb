# frozen_string_literal: true

require "test_helper"
require "support/carry_run"
require "support/git_itself"

class CarryTest < Minitest::Test
  def initialize(name)
    super
    @path = ENV.fetch("PATH")
    @result = nil
  end

  def setup = ENV["PATH"] = GitItself.first_in(@path)

  def teardown = ENV["PATH"] = @path

  def test_carries_a_fix_released_from_trunk_onto_the_line_and_starts_ci_there
    assert_match(%r{\ACarried \h{7} onto release/1.0 in \h{7}, and started ci.yml there.\n}, result.summary,
                 result.output)
  end

  def test_starts_the_settings_files_per_push_workflow_there_too
    assert_match(%r{^Started per-push.yml on release/1.0.$}, result.summary)
  end

  def test_cherry_picks_the_fix_with_a_line_that_names_it
    assert_match(/\Afix: round half to even\n\n\(cherry picked from commit \h{40}\)\n/, result.message)
  end

  def test_carries_onto_the_line_the_settings_files_policy_names_and_succeeds
    assert_equal [0, ["release/1.0"]], [result.status, result.summary.scan(%r{release/\d\.\d}).uniq]
  end

  def test_never_writes_the_token_in_its_output_or_its_summary
    refute_includes [result.output, result.summary].join, "secret-token"
  end

  private

  def result = @result ||= CarryRun.result
end
