# frozen_string_literal: true

require "test_helper"
require "support/rubygems_host_test_case"

class RubyGemsHostRefusalTest < RubyGemsHostTestCase
  def test_gives_the_first_line_rubygems_says_when_it_refuses_a_push
    refuse("You are not allowed to push this gem.\nSecond line.")

    assert_equal "RubyGems.org answered 403 to #{PUSH}: You are not allowed to push this gem.", refusal
  end

  def test_gives_no_more_than_two_hundred_characters_of_what_rubygems_says
    refuse("x" * 300)

    assert_equal "RubyGems.org answered 403 to #{PUSH}: #{'x' * 200}", refusal
  end

  def test_gives_the_status_alone_when_rubygems_says_nothing
    refuse("")

    assert_equal "RubyGems.org answered 403 to #{PUSH}", refusal
  end

  def test_reads_bytes_that_are_no_utf_eight
    refuse("bad #{[0xFF].pack('C')} byte")

    assert_equal "RubyGems.org answered 403 to #{PUSH}: bad � byte", refusal
  end

  private

  def refuse(text) = stand_in.says(PUSH, 403, text)

  def refusal = host.push("rubygems_key", "gem bytes").refusal.message
end
