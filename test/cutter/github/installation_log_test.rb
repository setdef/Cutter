# frozen_string_literal: true

require "test_helper"
require "support/installation_test_case"

class GitHubInstallationLogTest < InstallationTestCase
  def test_says_what_it_asks_and_never_writes_the_key_or_a_token
    mint

    assert_equal(lines.map { "Cutter: #{it.sub(' ', " #{stand_in.url}")}" }, log.string.lines(chomp: true))
  end

  def test_names_the_request_github_refused_and_nothing_it_answered
    stand_in.on(INSTALLATION, { message: "Not Found: ghs_secret" }, 404)

    assert_equal "GitHub answered 404 to #{INSTALLATION}", assert_raises(Cutter::GitHub::Error) { mint }.message
  end
end
