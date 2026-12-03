# frozen_string_literal: true

require "test_helper"
require "support/build_cop_command_test_case"

class BuildCopCommandRejectedTest < BuildCopCommandTestCase
  MESSAGE = "GitHub answered 404 to GET /repos/acme/invoice/installation"
  SAME = "#{MESSAGE}; a later run gets the same answer until you put your setup right".freeze

  def initialize(name)
    super
    @github = FakeCI.new(error: Cutter::GitHub::Rejected.new(MESSAGE, status: 404))
  end

  def test_fails_with_an_error_when_github_rejects_a_request_every_run_would_make
    assert_equal [1, "::error::#{SAME}\n"], [command, out.string]
  end

  def test_says_in_the_summary_that_a_later_run_gets_the_same_answer
    command

    assert_equal "#{SAME}\n", summary
  end

  def test_writes_no_action
    command

    assert_equal "action=none\ncommit=\nrun=\n", outputs
  end
end
