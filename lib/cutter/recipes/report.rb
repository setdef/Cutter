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

      def unchanged(change)
        found = change.found
        found.empty? ? nothing(change) : there(found)
      end

      private

      def there(found)
        states = found.map { "#{it.name} #{it.standing(@release)}" }.join(", ")
        @step.notice("#{@place.repository} has #{states}, so Cutter changed nothing there for #{@release.tag}")
        []
      end

      def nothing(change)
        kept_out = change.kept_out
        return passed_over(kept_out) if @release.tag.package?

        [kept_out || lack]
      end

      def passed_over(kept_out)
        # Not every package of a repository has to be a program.
        @step.notice(unpublished(kept_out))
        []
      end

      def unpublished(kept_out)
        return "#{lack}, so Cutter published nothing of it to #{@place}" unless kept_out

        "Cutter published nothing of the release #{@release.tag} to #{@place}, since #{kept_out}"
      end

      def lack = "the release #{@release.tag} has no file that a program is installed from there"
    end
  end
end
