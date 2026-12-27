# frozen_string_literal: true

module Cutter
  module Recipes
    class Report
      def initialize(step, place, release)
        @step = step
        # The package manager, and the repository of its recipes.
        @place = place
        @release = release
      end

      def published(recipes)
        @step.summarize("Published #{recipes.map(&:name).join(', ')} #{@release.version} to #{@place}.")
        []
      end

      def unchanged(found)
        return nothing if found.empty?

        there = found.map { "#{it.name} #{it.standing(@release)}" }.join(", ")
        @step.notice("#{@place.repository} has #{there}, so Cutter changed nothing there for #{@release.tag}")
        []
      end

      private

      def nothing
        tag = @release.tag
        text = "the release #{tag} has no file that a program is installed from there"
        return [text] unless tag.package?

        # Not every package of a repository has to be a program.
        @step.notice("#{text}, so Cutter published nothing of it to #{@place}")
        []
      end
    end
  end
end
