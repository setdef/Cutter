# frozen_string_literal: true

require "test_helper"
require "cutter/github/error"
require "support/bucket_test_case"
require "support/tap_test_case"

class RecipesMootTest < Minitest::Test
  # GitHub's releases by their tags, the one that the run published first.
  RELEASED = { "v1.3.0" => BucketTestCase::FILES, "v1.2.5" => {}, "v1.4.0" => {}, "pdf/v1.0.0" => {} }.freeze
  OLDER = InvoiceFormula::TEXT.gsub("1.2.0", "1.1.0").sub("class Invoice", "class InvoiceAT11")

  def test_closes_the_issues_of_earlier_releases_once_a_later_one_is_there
    assert_equal ["scoop releases", "scoop v1.3.0", "scoop v1.2.5"], RecipesMootTest.cleared(RELEASED)
  end

  def test_keeps_the_issue_of_a_release_that_a_held_formula_still_lacks
    files = { InvoiceFormula::PATH => InvoiceFormula::TEXT, "Formula/invoice@1.1.rb" => OLDER }
    released = { "v1.3.0" => TapTestCase::FILES, "v1.1.1" => {}, "v1.0.0" => {} }

    RecipeServer.serve(files) do |server|
      ran = RecipesRun.of(Cutter::Homebrew::CHANNEL, TapTestCase.place(server, TapTestCase::USUAL), released)

      assert_equal ["homebrew releases", "homebrew v1.3.0", "homebrew v1.0.0"], ran.issues.last
    end
  end

  def test_leaves_the_issues_to_the_next_release_when_github_lists_none
    assert_equal ["scoop releases", "scoop v1.3.0"], RecipesMootTest.cleared(RELEASED.merge("" => Cutter::GitHub::Error.new("502")))
  end

  def self.cleared(released)
    RecipeServer.serve(BucketTestCase::THERE) do |server|
      RecipesRun.of(Cutter::Scoop::CHANNEL, BucketTestCase.place(server, BucketTestCase::USUAL), released)
                .issues.last
    end
  end
end
