# frozen_string_literal: true

require "test_helper"
require "support/connect_recipes_test_case"

class RecipesRefusalTest < ConnectRecipesTestCase
  DISALLOWED = "acme doesn't allow deploy keys, so nothing changed; an owner of it turns them on under Deploy keys, " \
               "at https://github.com/organizations/acme/settings/member_privileges, and then you run this again"
  PRIVATE = "GitHub shows nobody a repository acme/invoice. A package manager downloads files with no login, so it " \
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

  def test_stops_for_an_organization_that_allows_no_deploy_keys
    hub.answer_for("acme", '{"deploy_keys_enabled_for_repositories":false}')

    assert_stopped DISALLOWED
  end

  def test_goes_on_for_an_organization_that_says_nothing_of_them
    hub.answer_for("acme", "{}")
    connect

    assert_equal 0, status
  end

  def test_refuses_a_private_project
    github.on("GET /repos/acme/invoice", {}, 404)

    assert_stopped PRIVATE
  end

  def test_takes_no_package
    connect("invoice")

    assert_includes err, "connect homebrew takes no package: one key serves them all"
  end

  private

  def assert_stopped(message, **)
    connect(**)

    assert_equal [2, "cutter: #{message}"], [status, err[/cutter: .*/]]
    assert_empty hub.asked.grep(/POST|PUT|create|set /)
  end
end
