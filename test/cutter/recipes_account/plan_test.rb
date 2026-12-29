# frozen_string_literal: true

require "test_helper"
require "support/connect_recipes_test_case"
require "support/invoice_formula"

class RecipesPlanTest < ConnectRecipesTestCase
  PLAN = <<~TEXT
    cutter connect homebrew will, for acme/invoice and its workflow ci.yml:
      acme/homebrew-tap   make the public repository
      Formula/invoice.rb  write it for 1.2.0
    cutter does this as you, through gh, GitHub's command line, and never sees your login.

    Next, run cutter connect homebrew without --dry-run.
  TEXT

  def test_says_what_it_will_do_and_does_nothing
    github.on("GET /repos/acme/homebrew-tap", {}, 404)
    connect("--dry-run")

    assert_equal PLAN, out
    assert_equal [0, []], [status, hub.changes]
  end

  def test_says_what_it_will_do_without_a_login_of_gh
    hub.log_out
    connect("--dry-run")

    assert_equal [0, [nil]], [status, GitHubStandIn::Request.credentials(github.requests, "/repos/")]
  end

  def test_leaves_out_the_repository_and_the_formula_that_are_there
    owner.fill({ InvoiceFormula::PATH => InvoiceFormula::TEXT })
    connect("--dry-run")

    refute_match(/make the public|write it for/, out)
  end

  def test_writes_no_formula_before_the_first_release
    owner.release
    connect("--dry-run")

    refute_includes out, "Formula"
  end
end
