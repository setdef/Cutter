# frozen_string_literal: true

require "support/untagged_test_case"
require "support/zero_line"

class ZeroLineTestCase < UntaggedTestCase
  def initialize(name)
    super
    # The line a passing run is for, by default release/0.11 with a fix that
    # no release has.
    @line = ZeroLine.new
  end

  private

  def run_line(tag, **state)
    @github = FakeGitHub.new(jobs: PASSED, **@line.held, **state)
    run_untagged(@line.variables, record: @line.recorded(tag))
  end
end
