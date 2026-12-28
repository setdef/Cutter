# frozen_string_literal: true

require "test_helper"
require "support/branch_run"
require "support/loopback"

class ReleaseDroppedTest < Minitest::Test
  def test_warns_and_succeeds_in_a_run_for_a_branch_whose_request_got_no_http_answer
    out, err, status = Loopback.answering("not HTTP\r\n\r\n") do |port|
      ReleaseRun.execute("http://127.0.0.1:#{port}", "secret-token", BranchRun::TRUNK)
    end

    assert_equal [0, true, false],
                 [status.exitstatus, out.include?("::warning::GET /repos/acme/invoice/"), err.include?(".rb:")]
  end
end
