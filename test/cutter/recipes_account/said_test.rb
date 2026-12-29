# frozen_string_literal: true

require "test_helper"
require "cutter/recipes_account/said"

class RecipesSaidTest < Minitest::Test
  SAID = Cutter::RecipesAccount::Said

  def test_says_it_ended_gh_after_what_gh_printed_which_tells_nothing_of_github
    said = SAID.new("", "gh: Not Found (HTTP 404)\n", false, 60)

    assert_equal "gh: Not Found (HTTP 404); gh didn't answer within 60 seconds, so cutter ended it; run this again",
                 assert_raises(Cutter::Unpublishable) { said.found_json }.message
  end

  def test_hides_each_secret_that_gh_printed
    printed = "ghp_a1B2 and github_pat_11AB_cd, ghs_1_ey.J9-x.y\n" \
              "proxy https://ada:pa55@proxy.example/ refused\n" \
              "> Authorization: token 0123abcd\n"

    assert_equal "[secret] and [secret], [secret]; proxy https://[secret]@proxy.example/ refused; " \
                 "> Authorization:[secret]", SAID.new("", printed, false).reason
  end

  def test_keeps_the_mask_that_gh_puts_over_a_token
    printed = "  - Token: gho_****\n\nGH_TOKEN is invalid\n"

    assert_equal "- Token: gho_****; GH_TOKEN is invalid", SAID.new("", printed, false).reason
  end

  def test_shows_bytes_that_are_no_utf8_and_characters_a_terminal_acts_on
    # A byte that no UTF-8 has, which RubyCritic's parser takes in no literal.
    byte = 255.chr.force_encoding(Encoding::UTF_8)
    said = SAID.new("", "Zugriff verweigert #{byte} \e[2J\r\n", false)

    assert_equal "Zugriff verweigert \u{FFFD} \\e[2J", said.reason
  end
end
