# frozen_string_literal: true

require "test_helper"
require "support/installation_test_case"

class GitHubInstallationIdTest < InstallationTestCase
  REFUSAL = "GitHub's answer to #{INSTALLATION} holds no installation ID that is a positive integer".freeze

  def test_puts_a_positive_integer_in_the_path_of_the_request_for_the_token
    stand_in.on(INSTALLATION, { id: 7 })
    stand_in.on("POST /app/installations/7/access_tokens", CannedApp.token("ghs_seven"), 201)

    assert_equal "ghs_seven", mint
  end

  def test_refuses_an_id_that_is_no_positive_integer_before_any_other_request
    [0, -1, 1.5, 42.0, "42", "../../x", "42/../7", nil, true, [42], { id: 42 }].each do |id|
      refuse({ id: })
    end
  end

  def test_refuses_an_answer_with_no_id
    refuse({ message: "Not here" })
  end

  def test_refuses_an_answer_that_is_no_object
    refuse([42])
  end

  def test_says_nothing_of_the_answers_body
    stand_in.on(INSTALLATION, { id: "ghs_secret/../x" })

    assert_equal REFUSAL, assert_raises(Cutter::GitHub::Error) { mint }.message
  end

  def test_says_nothing_of_an_answer_that_is_no_json_and_asks_for_no_token
    stand_in.raw(INSTALLATION, "<html>ghs_secret</html>")

    message = assert_raises(Cutter::GitHub::Error) { mint }.message

    assert_equal ["GitHub's answer to #{INSTALLATION} is not JSON", [INSTALLATION]], [message, lines]
  end

  def test_keeps_the_text_of_an_answer_that_is_no_json_out_of_the_errors_cause_too
    stand_in.raw(INSTALLATION, "<html>ghs_secret</html>")

    error = assert_raises(Cutter::GitHub::Error) { mint }

    assert_nil error.cause
  end

  private

  def refuse(answer)
    stand_in.on(INSTALLATION, answer)

    assert_raises(Cutter::GitHub::Error) { mint }
    assert_equal [INSTALLATION], lines
    requests.clear
  end
end
