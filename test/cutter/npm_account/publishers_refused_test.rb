# frozen_string_literal: true

require "test_helper"
require "support/npm_publishers_test_case"

class NpmAccountPublishersRefusedTest < NpmPublishersTestCase
  def test_says_so_when_npm_doesnt_list_what_it_took
    assert_equal Cutter::NpmAccount::OwnPublishers::UNSEEN, settled([""]).first
  end

  def test_gives_what_npm_says_to_each_request
    refused = { "code" => "E403", "summary" => "403 Forbidden" }

    assert_equal(["npm says: 403 Forbidden"] * 4,
                 [settled([refused]), settled([list(OURS)], "trust revoke" => [refused]),
                  settled([""], "trust github" => [refused]), settled(["", refused])].map(&:first))
  end

  def test_asks_again_for_a_package_that_npm_has_only_just_taken
    missing = { "code" => "E404", "summary" => "404 Not Found" }

    assert_nil settled([missing, missing, list(OURS)], used: ["u1"]).first
    assert_equal [5, 5], pauses
  end

  def test_gives_up_on_a_package_that_npm_never_shows
    assert_equal "npm says: 404 Not Found", settled([{ "code" => "E404", "summary" => "404 Not Found" }]).first
    assert_equal 55, pauses.sum
  end
end
