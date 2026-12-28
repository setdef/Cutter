# frozen_string_literal: true

require "test_helper"
require "json"
require "support/connect_recipes_test_case"

class RecipesSetupTest < ConnectRecipesTestCase
  ENVIRONMENT = "repos/acme/invoice/environments/homebrew"
  WRITE = "api --method PUT repos/acme/homebrew-tap/contents/Formula/invoice.rb --input -"
  ASKED = ["auth status --hostname github.com", "api --method GET orgs/acme",
           "repo create acme/homebrew-tap --public --add-readme --description What Homebrew installs",
           "api --method GET #{ENVIRONMENT}", "api --method PUT #{ENVIRONMENT} --input -",
           *(["api --method POST #{ENVIRONMENT}/deployment-branch-policies --input -"] * 3),
           ConnectedOwner::LIST, ConnectedOwner::ADD, ConnectedOwner::SET, WRITE].freeze

  def setup
    super
    hub.fail("api --method GET #{ENVIRONMENT}", "gh: Not Found (HTTP 404)")
  end

  def test_makes_everything_after_one_yes
    github.on("GET /repos/acme/homebrew-tap", {}, 404)
    connect

    assert_equal [0, ASKED], [status, hub.asked]
  end

  def test_gives_github_the_public_half_of_a_key_that_may_write
    connect
    added = JSON.parse(hub.given(ConnectedOwner::ADD))

    assert_equal ["Cutter, for the Homebrew releases of acme/invoice", false], added.values_at("title", "read_only")
    assert_match(/\Assh-ed25519 /, added.fetch("key"))
  end

  def test_gives_the_project_the_private_half_and_shows_it_to_nobody
    connect

    assert_match(/\A-----BEGIN OPENSSH PRIVATE KEY-----/, hub.given(ConnectedOwner::SET))
    refute_includes out + err + hub.asked.join, "PRIVATE KEY"
  end

  def test_says_what_is_there_and_what_comes_next
    connect

    assert_includes out, "HOMEBREW_TAP_KEY: it holds a key that may write to acme/homebrew-tap\n" \
                         "Formula/invoice.rb: it installs 1.2.0\n\nCommit the job, and push it. Your next release " \
                         "goes to Homebrew, and nobody does anything for one.\n"
  end
end
