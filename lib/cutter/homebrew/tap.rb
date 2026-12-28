# frozen_string_literal: true

require_relative "../recipes/first_recipes"
require_relative "../recipes/program_archives"
require_relative "archives"
require_relative "first_formula"
require_relative "formula"

module Cutter
  module Homebrew
    class Tap
      # Where Homebrew looks for a tap's formulas: in the first of these that
      # is there, or else beside the tap's other files.
      FOLDERS = %w[Formula HomebrewFormula].freeze

      def initialize(checkout, audit, project)
        @checkout = checkout
        @project = project
        @audit = audit
      end

      # @dynamic checkout
      attr_reader :checkout

      def recipes = paths.filter_map { |path| checkout.read(path)&.then { Formula.new(path, it) } }

      def first(release)
        formulas = FirstFormula.all(@project, release).map { it.formula(folder || home) }
        Recipes::FirstRecipes.new(formulas, Recipes::ProgramArchives.new(release, Archives::FORM).versioned, "formula")
      end

      def following(found, _release) = found

      def sound?(formula) = @audit.sound?(formula.name)

      def faults(formula) = @audit.faults_apart(formula.name)

      private

      def paths = Dir.glob([*folder, *("**" if folder), "*.rb"].join("/"), base: checkout.folder).sort

      def home = (FOLDERS.fetch(0) if paths.empty?)

      def folder = FOLDERS.find { File.directory?(File.join(checkout.folder, it)) }
    end
  end
end
