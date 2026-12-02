# frozen_string_literal: true

require "test_helper"
require "stringio"
require "cutter/github/app"
require "support/app_key"
require "support/client_test_case"

class GitHubClientAppTest < ClientTestCase
  def test_has_an_app_when_the_caller_names_one
    assert_equal([true, nil], app_cop("1234", AppKey::PEM).then { [it.app?, it.problem] })
  end

  def test_has_no_app_and_no_problem_without_one
    assert_equal [false, nil], [cop.app?, cop.problem]
  end

  def test_gives_the_problem_of_an_app_named_without_a_key
    assert_equal "the app-id input is set, but the build cop got no app-private-key secret",
                 app_cop("1234", "").problem
  end

  def test_says_first_that_it_got_no_token
    tokenless = Cutter::GitHub::Connection.new(stand_in.url, "", StringIO.new)
    cop = Cutter::GitHub::BuildCopClient.new(tokenless, "acme/invoice", Cutter::GitHub::App.new("1234", "", Time))

    assert_equal "the build cop got no GitHub token on standard input", cop.problem
  end

  private

  def app_cop(id, pem)
    Cutter::GitHub::BuildCopClient.new(connection, "acme/invoice", Cutter::GitHub::App.new(id, pem, Time))
  end
end
