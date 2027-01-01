# frozen_string_literal: true

require "test_helper"
require "support/rubygems_host_test_case"

class RubyGemsHostLimitTest < RubyGemsHostTestCase
  def test_answers_that_the_limit_on_pushes_is_reached
    stand_in.says(PUSH, 429, "Retry later")

    assert_predicate host.push("rubygems_key", "gem bytes"), :limited?
  end

  def test_answers_that_a_refusal_is_not_the_limit
    stand_in.on(PUSH, {}, 403)

    refute_predicate host.push("rubygems_key", "gem bytes"), :limited?
  end
end
