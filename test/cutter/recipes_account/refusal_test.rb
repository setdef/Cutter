# frozen_string_literal: true

require "test_helper"
require "support/connect_recipes_test_case"

class RecipesRefusalTest < ConnectRecipesTestCase
  PRIVATE = "GitHub has no public repository acme/invoice. A package manager downloads files with no login, so it " \
            "can install nothing of a private one"

  def test_stops_at_anything_but_a_yes
    %W[n\n \n].each { |answer| assert_stopped("nothing changed, since you didn't answer y", answer:) }
  end

  def test_stops_without_a_login_of_gh
    hub.fail("auth status --hostname github.com", "You are not logged into any accounts on github.com")

    assert_stopped "gh has no login for github.com; run gh auth login, then run this again (gh auth status: " \
                   "You are not logged into any accounts on github.com)"
  end

  def test_shows_what_gh_printed_when_it_fails_for_another_cause
    hub.fail("auth status --hostname github.com", "gh: this computer's policy allows gh in a terminal alone")

    assert_stopped "gh auth status failed; run this again after you fix this: " \
                   "gh: this computer's policy allows gh in a terminal alone"
  end

  def test_refuses_a_private_project
    [[{}, 404], [{ **RecipeServer::SAID, "private" => true }, 200]].each do |answer|
      github.on("GET /repos/acme/invoice", *answer)

      assert_stopped PRIVATE
    end
  end

  def test_takes_no_package
    connect("invoice")

    assert_includes err, "connect homebrew takes no package: one tap holds them all"
  end

  private

  def assert_stopped(message, **)
    connect(**)

    assert_equal [2, "cutter: #{message}"], [status, err[/cutter: .*/]]
    assert_empty hub.asked.grep(/POST|PUT|create|set /)
  end
end
