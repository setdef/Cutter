# frozen_string_literal: true

require "test_helper"
require "cutter/recipes/edit"

class RecipesEditTest < Minitest::Test
  def test_makes_edits_given_in_any_order
    edits = [Cutter::Recipes::Edit.new(6, 5, "Bob"), Cutter::Recipes::Edit.new(0, 5, "Goodbye")]

    assert_equal "Goodbye Bob!", Cutter::Recipes::Edit.all("Hello Alice!", edits)
  end

  def test_takes_out_the_first_the_middle_and_the_last_line
    text = "one\ntwo\nthree"
    without = [0, 5, 9].map { Cutter::Recipes::Edit.all(text, [Cutter::Recipes::Edit.without_line(text, it)]) }

    assert_equal %W[two\nthree one\nthree one\ntwo\n], without
  end
end
