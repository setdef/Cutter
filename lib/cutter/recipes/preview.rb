# frozen_string_literal: true

require "English"
require_relative "../git"
require_relative "../github/error"
require_relative "../unpublishable"
require_relative "built"

module Cutter
  module Recipes
    class Preview
      NOTHING = "The artifact holds no file that a program is installed from."

      def initialize(place, step)
        @place = place
        @step = step
      end

      def show(folder, published)
        lines = lines_of(folder, published)
        @step.summarize(lines.empty? ? NOTHING : lines.join("\n"))
      end

      private

      def lines_of(folder, published)
        built = Built.new(published.project, folder)
        built.releases(published.prefixes).flat_map { said(it) }
      rescue GitHub::Error, Unpublishable
        [unsaid]
      end

      def said(release)
        @place.previewed(release)
      rescue GitHub::Error, GitFailure, Unpublishable
        # Nobody asked for a release, so what stops the preview is no failure,
        # and what stops one package's holds back no other's.
        [unsaid]
      end

      def unsaid = "Cutter can't tell what it would publish to #{@place}: #{$ERROR_INFO}"
    end
  end
end
