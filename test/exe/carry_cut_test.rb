# frozen_string_literal: true

require "test_helper"
require "support/cut_carry"
require "support/git_itself"

class CarryCutTest < Minitest::Test
  def initialize(name)
    super
    @path = ENV.fetch("PATH")
  end

  def setup = ENV["PATH"] = GitItself.first_in(@path)

  def teardown = ENV["PATH"] = @path

  def test_carries_a_fix_of_a_release_from_a_commit_that_no_branch_holds
    summary, output, message = CutCarry.result.to_h.values_at(:summary, :output, :message)

    assert_match(%r{\ACarried \h{7} onto release/1.0 in \h{7}, and started ci.yml there.\n}, summary, output)
    assert_match(/\Afix: round half to even\n\n\(cherry picked from commit \h{40}\)\n/, message)
  end
end
