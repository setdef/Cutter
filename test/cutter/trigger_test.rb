# frozen_string_literal: true

require "test_helper"
require "cutter/trigger"

class TriggerTest < Minitest::Test
  def initialize(name)
    super
    @env = { "GITHUB_EVENT_NAME" => "push", "GITHUB_REF_TYPE" => "branch" }
  end

  def test_runs_for_a_branch_of_fixes_to_one_minor_version
    assert_equal [nil, nil, nil], refusals(%w[release/1.0 release/0.4 release/12.30])
  end

  def test_refuses_a_branch_whose_name_goes_past_the_two_numbers
    names = ["release/1.0.1", "release/1.0-fix", "release/1.0/next", "release/1.0\nrelease/1.1", "xrelease/1.0",
             "release/1", "release/1.", "release/.1", "release/1.x"]

    assert_equal names, names.zip(refusals(names)).select { |name, refusal| refusal&.end_with?(name) }.map(&:first)
  end

  def test_refuses_a_branch_whose_numbers_have_a_leading_zero
    names = %w[release/01.0 release/1.00]

    assert_equal names, names.zip(refusals(names)).select { |name, refusal| refusal&.end_with?(name) }.map(&:first)
  end

  private

  def refusals(branches)
    branches.map { |branch| Cutter::Trigger.new(@env.merge("GITHUB_REF_NAME" => branch)).refusal }
  end
end
