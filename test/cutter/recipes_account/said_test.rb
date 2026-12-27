# frozen_string_literal: true

require "test_helper"
require "cutter/recipes_account/said"

class RecipesSaidTest < Minitest::Test
  def test_says_it_ended_gh_after_what_gh_printed_which_tells_nothing_of_github
    said = Cutter::RecipesAccount::Said.new("", "gh: Not Found (HTTP 404)\n", false, 60)

    assert_equal "gh: Not Found (HTTP 404); gh didn't answer within 60 seconds, so cutter ended it; run this again",
                 assert_raises(Cutter::Unpublishable) { said.found }.message
  end
end
