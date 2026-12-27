# frozen_string_literal: true

require "cutter/homebrew/first_formula"
require "cutter/recipes/project"
require "support/invoice_release"
require "support/recipe_server"

module FirstFormulas
  def self.of(release, said = {})
    Cutter::Homebrew::FirstFormula.all(Cutter::Recipes::Project.new(RecipeServer::SAID.merge(said)), release).map { it.formula("Formula") }
  end

  def self.text(name, said = {}) = of(InvoiceRelease.of("v1.3.0", name), said).fetch(0).text
end
