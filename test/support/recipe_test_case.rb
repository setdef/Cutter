# frozen_string_literal: true

require "support/recipes_run"

class RecipeTestCase < Minitest::Test
  def self.publish(server, given)
    given = self::USUAL.merge(given)
    RecipesRun.of(self::CHANNEL, place(server, given), { given.fetch(:tag) => given.fetch(:files) })
  end

  private

  attr_reader :ran

  def publish(server, **given) = @ran = self.class.publish(server, given)
end
