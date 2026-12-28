# frozen_string_literal: true

require "test_helper"
require "support/app_key_test_case"

class RecipesAppKeyRefusedTest < AppKeyTestCase
  MISSING = "the job got no GitHub App; give it app-id, app-environment, and the app-private-key secret"
  UNINSTALLED = "your GitHub App can't push to #{TAP}; install it there, with Contents read and write".freeze

  def test_says_that_the_job_got_no_app = assert_equal(MISSING, refusal(id: "", pem: ""))

  def test_says_what_is_wrong_with_half_of_an_app
    assert_equal "the app-id input is set, but the homebrew job got no app-private-key secret", refusal(pem: "")
  end

  def test_says_where_to_install_an_app_that_github_knows_nothing_of_there
    stand_in.on("GET /repos/#{TAP}/installation", {}, 404)

    assert_equal UNINSTALLED, refusal
  end

  def test_leaves_a_failure_of_githubs_as_it_is
    stand_in.on("GET /repos/#{TAP}/installation", {}, 502)

    assert_raises(Cutter::GitHub::Error) { key.with { flunk } }
  end

  private

  def refusal(**) = assert_raises(Cutter::Unpublishable) { key(**).with { flunk } }.message
end
