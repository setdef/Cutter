# frozen_string_literal: true

require "test_helper"
require "stringio"
require "cutter/github/id_token"
require "support/github_stand_in"

class GitHubIdTokenTest < Minitest::Test
  TOKEN = "GET /idtoken?api-version=2.0&audience=rubygems.org"

  def initialize(name)
    super
    @stand_in = GitHubStandIn.new
  end

  def setup = @stand_in.start

  def teardown = @stand_in.stop

  def test_asks_github_for_a_token_for_the_audience
    @stand_in.on(TOKEN, { "value" => "id.token" })

    assert_equal "id.token", id_token("request-token").for("rubygems.org")
  end

  def test_asks_with_the_request_token
    @stand_in.on(TOKEN, { "value" => "id.token" })
    id_token("request-token").for("rubygems.org")

    assert_equal "Bearer request-token", @stand_in.requests.first.headers["authorization"]
  end

  def test_fails_when_github_refuses
    assert_equal "GitHub answered 404 to #{TOKEN}", refusal(id_token("request-token"))
  end

  def test_asks_nothing_without_a_request_token
    assert_equal [Cutter::GitHub::IdToken::MISSING, []], [refusal(id_token("")), @stand_in.requests]
  end

  def test_asks_nothing_without_a_url
    assert_equal Cutter::GitHub::IdToken::MISSING,
                 refusal(Cutter::GitHub::IdToken.new("", "request-token", StringIO.new))
  end

  private

  def id_token(request_token)
    Cutter::GitHub::IdToken.new("#{@stand_in.url}/idtoken?api-version=2.0", request_token, StringIO.new)
  end

  def refusal(id_token) = assert_raises(Cutter::GitHub::Error) { id_token.for("rubygems.org") }.message
end
