# frozen_string_literal: true

require "test_helper"
require "support/client_test_case"

class GitHubErrorStatusTest < ClientTestCase
  def test_carries_the_status_of_an_answer_it_did_not_expect
    stand_in.on("GET #{REPO}/tags?per_page=100", { message: "Resource not accessible by secret-token" }, 403)

    assert_equal 403, raised.status
  end

  def test_carries_the_status_of_an_answer_that_is_no_json
    stand_in.raw("GET #{REPO}/tags?per_page=100", "<html>secret-token</html>")

    assert_equal 200, raised.status
  end

  private

  def raised = assert_raises(Cutter::GitHub::Error) { client.tags }
end
