# frozen_string_literal: true

require "test_helper"
require "support/build_cop_settings_test_case"

class BuildCopCommandSettingsUnreadTest < BuildCopSettingsTestCase
  def test_asks_for_the_file_only_with_a_token
    @github = TokenlessCI.new(**held, settings: "build-cop: {days: 1}\n")
    command

    assert_empty github.read
  end

  def test_warns_and_succeeds_when_github_fails_to_give_the_file
    with_file(Cutter::GitHub::Error.new("GitHub answered 502 to GET /contents"))

    assert_equal [0, "::warning::GitHub answered 502 to GET /contents; the build cop's next run decides again from " \
                     "GitHub's answers\n"], [command, out.string]
  end

  def test_files_the_setup_issue_when_github_refuses_the_file_every_run
    with_file(Cutter::GitHub::Rejected.new("GitHub answered 403 to GET /contents", status: 403))
    command(ISSUES)

    assert_equal [TITLE], filed.map(&:title)
  end
end
