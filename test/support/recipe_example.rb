# frozen_string_literal: true

module RecipeExample
  def self.hashed(text) = text.gsub(/<([a-c])>/) { Regexp.last_match(1).to_s * 64 }

  def of(text = self::TEXT, name: "invoice") = self::RECIPE.new(format(self::AT, name), text)

  def with(old, new) = of(self::TEXT.gsub(old, new))
end
