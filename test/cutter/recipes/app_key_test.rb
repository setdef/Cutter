# frozen_string_literal: true

require "test_helper"
require "support/app_key_test_case"

class RecipesAppKeyTest < AppKeyTestCase
  def test_asks_for_a_token_that_can_write_to_the_tap_alone_and_change_no_workflow
    key.with { nil }

    assert_equal({ "repositories" => ["homebrew-tap"], "permissions" => { "contents" => "write" } },
                 requests.last.json)
  end

  def test_gives_git_the_token_in_a_file_and_hides_it_in_the_log
    settings = key.with(&:itself)

    refute_includes settings.join, CannedApp::TOKEN
    assert_equal "::add-mask::#{CannedApp::TOKEN}\n", out.string
  end

  def test_shows_no_key_when_something_prints_it = refute_includes(key.inspect, "PRIVATE")
end
