# frozen_string_literal: true

require "test_helper"
require "cutter/github/json_web_token"
require "support/app_key"

class GitHubJSONWebTokenTest < Minitest::Test
  JSONWebToken = Cutter::GitHub::JSONWebToken

  def test_encodes_with_a_dash_for_plus_and_an_underscore_for_slash_and_no_padding
    # In standard base64 these bytes are `++++` and `+/8=`.
    assert_equal(%w[---- -_8], [[0xfb, 0xef, 0xbe], [0xfb, 0xff]].map { JSONWebToken.encode(it.pack("C*")) })
  end

  def test_signs_a_token_of_three_parts_that_only_base64url_characters_make
    token = JSONWebToken.new("1234", AppKey::KEY, Time.now).signed

    assert_match(/\A[\w-]+\.[\w-]+\.[\w-]+\z/, token)
  end
end
