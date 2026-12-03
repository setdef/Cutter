# frozen_string_literal: true

require "test_helper"
require "support/installation_test_case"

class GitHubInstallationRejectedTest < InstallationTestCase
  def test_raises_rejected_when_the_app_is_not_installed_on_the_repository
    stand_in.on(INSTALLATION, { message: "Not Found" }, 404)

    error = assert_raises(Cutter::GitHub::Rejected) { mint }
    assert_equal ["GitHub answered 404 to #{INSTALLATION}", 404], [error.message, error.status]
  end

  def test_raises_rejected_when_github_refuses_the_token
    stand_in.on(TOKENS, { message: "Unprocessable" }, 422)

    assert_equal 422, assert_raises(Cutter::GitHub::Rejected) { mint }.status
  end

  def test_leaves_a_failure_of_github_as_the_error_that_a_later_run_decides_again
    stand_in.on(INSTALLATION, { message: "Bad gateway" }, 502)

    error = assert_raises(Cutter::GitHub::Error) { mint }
    assert_equal [Cutter::GitHub::Error, 502], [error.class, error.status]
  end
end
