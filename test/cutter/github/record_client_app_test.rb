# frozen_string_literal: true

require "test_helper"
require "cutter/github/record_client"
require "support/client_test_case"

class GitHubRecordClientAppTest < ClientTestCase
  def test_has_an_app_when_the_caller_named_one
    recorder = recorder("1234", AppKey::PEM)

    assert_equal [true, nil], [recorder.app?, recorder.app_problem]
  end

  def test_has_no_app_and_no_problem_without_an_id_or_a_key
    recorder = recorder("", "")

    assert_equal [false, nil], [recorder.app?, recorder.app_problem]
  end

  def test_gives_the_apps_problem
    assert_equal "the app-id input is set, but the record step got no app-private-key secret",
                 recorder("1234", "").app_problem
  end

  def test_asks_github_nothing
    recorder("1234", AppKey::PEM).then { [it.app?, it.app_problem] }

    assert_empty stand_in.requests
  end

  private

  def recorder(id, pem)
    Cutter::GitHub::RecordClient.new(connection, "acme/invoice", "7", app_token(id, pem, reader: "the record step"))
  end
end
