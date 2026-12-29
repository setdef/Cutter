# frozen_string_literal: true

require "test_helper"
require "support/connect_winget_test_case"

class WinGetAccountPlanTest < ConnectWinGetTestCase
  def test_says_what_it_would_do_without_a_login
    owner.forked(404)
    owner.hub.log_out
    connect("--dry-run")

    assert_equal [0, []], [status, asked.grep(/set |PUT|POST/)]
    assert_match(%r{^  acme-bot/winget-pkgs +fork microsoft/winget-pkgs there, as the account$}, out)
  end

  def test_says_what_a_person_has_to_have_and_what_the_token_reaches
    connect("--dry-run")

    assert_includes out, "Before you start, have a GitHub account acme-bot that can't write to acme/invoice."
    assert_includes out, "That can write to every public repository that acme-bot can write to. It\ndoesn't end"
  end

  def test_says_before_it_starts_that_a_person_agrees_to_microsofts_terms
    owner.forked(404)
    connect("--dry-run")

    assert_includes out, "Only a person can agree to Microsoft's\nContributor License Agreement as that account"
    assert_includes out, "cutter never agrees for you."
  end
end
