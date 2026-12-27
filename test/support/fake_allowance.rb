# frozen_string_literal: true

require "cutter/github/allowance"

module FakeAllowance
  def allow(left, resets = nil)
    # As GitHub's answers say. Until a test gives a number, they say nothing.
    @allowance = Cutter::GitHub::Allowance.new(left, resets)
  end

  def allowance = @allowance ||= allow(nil)
end
