# frozen_string_literal: true

require "test_helper"
require "support/build_cop_command_test_case"

class BuildCopCommandStopTest < BuildCopCommandTestCase
  class Tokenless < FakeCI
    def problem = "the build cop got no GitHub token on standard input"
  end

  def test_stops_without_a_token_and_asks_nothing
    @github = Tokenless.new

    assert_equal [1, "::error::the build cop got no GitHub token on standard input\n", []],
                 [command, out.string, github.requests]
  end
end
