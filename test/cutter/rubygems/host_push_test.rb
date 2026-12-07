# frozen_string_literal: true

require "test_helper"
require "support/rubygems_host_test_case"

class RubyGemsHostPushTest < RubyGemsHostTestCase
  def test_pushes_the_bytes_with_the_key
    stand_in.on(PUSH, {}, 201)
    host.push("rubygems_key", "gem bytes")
    request = stand_in.requests.first

    assert_equal ["gem bytes", "rubygems_key", "application/octet-stream"],
                 [request.body, *request.headers.values_at("authorization", "content-type")]
  end

  def test_writes_each_request_to_the_log_without_the_key
    stand_in.on(PUSH, {}, 201)
    host.push("rubygems_key", "gem bytes")

    assert_equal "Cutter: POST #{stand_in.url}/api/v1/gems\n", log.string
  end

  def test_answers_that_a_push_went_through
    stand_in.on(PUSH, {}, 200)

    assert_predicate host.push("rubygems_key", "gem bytes"), :pushed?
  end

  def test_answers_that_rubygems_has_the_version
    stand_in.on(PUSH, {}, 409)

    assert_equal([false, true], host.push("rubygems_key", "gem bytes").then { [it.pushed?, it.taken?] })
  end
end
