# frozen_string_literal: true

require "test_helper"
require "support/first_formulas"
require "support/tap_test_case"

class HomebrewTapTest < TapTestCase
  BOT = "<github-actions[bot]> <41898282+github-actions[bot]@users.noreply.github.com>"
  # A tap's files, and where Homebrew then looks for a new formula.
  PLACES = { { "README.md" => "x" } => "Formula/invoice.rb", { "billing.rb" => "" } => "invoice.rb",
             { "HomebrewFormula/b/billing.rb" => "" } => "HomebrewFormula/invoice.rb" }.freeze

  def test_puts_the_release_in_the_formula_that_has_the_projects_addresses
    RecipeServer.serve(THERE) do |server|
      publish(server)

      assert_equal InvoiceFormula::TEXT.gsub("v1.2.0", "v1.3.0").lines.grep(/url/),
                   server.file(InvoiceFormula::PATH).lines.grep(/url/)
      assert_equal "invoice 1.3.0 #{BOT}", server.log.first
    end
  end

  def test_says_what_it_published_and_closes_the_releases_issue
    RecipeServer.serve(THERE) { publish(it) }

    assert_equal "Published invoice 1.3.0 to Homebrew, in acme/shelf.\n", ran.summary
    assert_equal [[], ["homebrew releases", "homebrew v1.3.0"]], ran.issues
  end

  def test_writes_the_first_formula_where_homebrew_looks_for_one
    PLACES.each { |files, path| assert_includes first(files, path), "class Invoice < Formula\n  desc \"Sends" }
  end

  private

  def first(files, path)
    RecipeServer.serve(files) do |server|
      publish(server)
      server.file(path)
    end
  end
end
