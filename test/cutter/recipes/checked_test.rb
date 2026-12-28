# frozen_string_literal: true

require "test_helper"
require "cutter/recipes/checked"

class RecipesCheckedTest < Minitest::Test
  Recipe = Data.define(:path, :text)
  NEW = Recipe.new("Formula/invoice.rb", "new")
  CHECKED = Cutter::Recipes::Checked
  STALE = "the check of Formula/invoice.rb didn't run on what is there now; run the check job again, " \
          "and the push follows it"

  def self.read(faults, stopped = []) = CHECKED.read(CHECKED.new(faults, stopped).to_s)

  def test_passes_a_recipe_that_the_check_found_nothing_in
    assert RecipesCheckedTest.read({ CHECKED.digest(NEW) => [] }).sound?(NEW)
  end

  def test_gives_the_faults_of_one_that_it_did
    checked = RecipesCheckedTest.read({ CHECKED.digest(NEW) => ["a fault"] })

    refute checked.sound?(NEW)
    assert_equal ["a fault"], checked.faults_apart(NEW)
  end

  def test_refuses_a_recipe_that_changed_since_the_check
    assert_equal STALE, refusal(RecipesCheckedTest.read({ CHECKED.digest(NEW.with(text: "old")) => [] }))
  end

  def test_says_what_stopped_the_check
    assert_equal "#{STALE}: brew audit failed", refusal(RecipesCheckedTest.read({}, ["brew audit failed"]))
  end

  def test_takes_an_output_that_it_cant_read_for_no_check
    ["", "[]", "{", '{"faults":3}'].each { |text| assert_equal STALE, refusal(CHECKED.read(text)) }
  end

  private

  def refusal(checked) = assert_raises(Cutter::Unpublishable) { checked.sound?(NEW) }.message
end
