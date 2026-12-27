# frozen_string_literal: true

require "test_helper"
require "cutter/rubygems/owner"
require "support/rubygems_api_test_case"

class RubyGemsOwnerTest < RubyGemsApiTestCase
  LIST = "GET /api/v1/gems/invoice/trusted_publishers"
  ADD = "POST /api/v1/gems/invoice/trusted_publishers"
  # A publisher that is listed or not, whatever the list.
  Publisher = Struct.new(:there, :form) do
    def listed?(_publishers) = there
  end

  def test_adds_a_publisher_that_isnt_there
    stand_in.on(LIST, [])
    stand_in.on(ADD, {}, 201)
    trust(false)

    assert_equal(%w[a=1 rubygems_key], sent(ADD).then { [it.body, it.headers["authorization"]] })
  end

  def test_adds_nothing_when_the_publisher_is_there
    stand_in.on(LIST, [])
    trust(true)

    assert_equal [LIST], stand_in.requests.map(&:line)
  end

  def test_says_what_rubygems_says_when_the_account_is_no_owner
    stand_in.says(LIST, 403, "You do not have permission.")

    assert_refused("RubyGems.org answered 403 to #{LIST}: You do not have permission.") { trust(false) }
  end

  def test_adds_nothing_after_an_answer_that_is_no_list
    stand_in.says(LIST, 200, "<html>Sign in to the network</html>")

    assert_refused("RubyGems.org answered 200 to #{LIST}: the answer is no list Cutter can read") { trust(false) }
  end

  def test_shows_no_key_when_something_inspects_it
    assert_equal "#<Cutter::RubyGems::Owner>", owner.inspect
  end

  private

  def owner = Cutter::RubyGems::Owner.new(api, "rubygems_key")

  def trust(there) = owner.trust("invoice", Publisher.new(there, "a=1"))
end
