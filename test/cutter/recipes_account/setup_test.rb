# frozen_string_literal: true

require "test_helper"
require "support/connect_recipes_test_case"
require "support/invoice_formula"

class RecipesSetupTest < ConnectRecipesTestCase
  WRITE = "api --method PUT repos/acme/homebrew-tap/contents/Formula/invoice.rb --input -"
  MADE = ["repo create acme/homebrew-tap --public --add-readme --description What Homebrew installs", WRITE].freeze
  NEXT = "Next, install your GitHub App on acme/homebrew-tap, with Contents read and write, if it isn't there: %s\n" \
         "Then commit the job, and push it. Your next release goes to Homebrew, and nobody does anything for one.\n"
  ORGANIZATION = { **RecipeServer::SAID, "owner" => { "login" => "acme", "type" => "Organization" } }.freeze

  def test_makes_everything_after_one_yes
    github.on("GET /repos/acme/homebrew-tap", {}, 404)
    connect

    assert_equal [0, MADE], [status, hub.changes]
  end

  def test_reads_github_through_gh_with_its_login
    connect

    assert_equal [FakeGh::LOGIN], GitHubStandIn::Request.credentials(github.requests, "/repos/")
  end

  def test_says_what_is_there_and_shows_the_page_that_installs_the_app
    connect

    assert_includes out, "Formula/invoice.rb: it installs 1.2.0\n\n"
    assert_operator out, :end_with?, format(NEXT, "https://github.com/settings/installations")
  end

  def test_shows_the_page_of_an_organization
    github.on("GET /repos/acme/invoice", ORGANIZATION)
    connect

    assert_includes out, format(NEXT, "https://github.com/organizations/acme/settings/installations")
  end

  def test_shows_the_page_when_everything_else_is_there
    owner.fill({ InvoiceFormula::PATH => InvoiceFormula::TEXT })
    connect

    assert_equal [0, []], [status, hub.changes]
    assert_includes out, "install your GitHub App on acme/homebrew-tap"
  end

  def test_says_to_run_it_again_after_a_step_that_failed
    hub.fail(WRITE, "gh: Oops (HTTP 500)")
    connect

    assert_equal 1, status
    assert_includes out, "Formula/invoice.rb: gh: Oops (HTTP 500)\n\nPut right what stopped it, then run this again."
  end
end
