# frozen_string_literal: true

require "test_helper"
require "support/security_key_test_case"

class SecurityKeyTest < SecurityKeyTestCase
  def test_gives_the_code_once_the_person_has_used_the_key
    stands("pending")
    code = key { stands("success", "abc") if it.size == 3 }.code

    assert_equal ["abc", [3, 3, 3]], [code, naps]
  end

  def test_shows_the_link_with_the_port_that_the_page_reports_to
    answer = nil
    stands("success", "abc")
    key { answer = Net::HTTP.get_response(URI("http://127.0.0.1:#{err.string[/tok\?port=(\d+)/, 1]}/?code=abc")) }.code

    assert_equal %w[success https://rubygems.org], [answer.body, answer["access-control-allow-origin"]]
  end
end
