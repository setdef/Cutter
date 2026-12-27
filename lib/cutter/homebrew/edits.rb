# frozen_string_literal: true

require_relative "../recipes/edit"

module Cutter
  module Homebrew
    class Edits
      def initialize(stanzas, release)
        @stanzas = stanzas
        @release = release
      end

      def in(text) = Recipes::Edit.all(text, sources + versions + rebuilds(text))

      private

      def found = @stanzas.sources_of(@release)

      def sources = found.flat_map { it.edits(@release) }

      def versions
        before = found.map { it.version.to_s }
        @stanzas.versions.select { before.include?(it.text) }.map { it.edit(@release.version.to_s) }
      end

      def rebuilds(text)
        # Homebrew counts the rebuilds of one version, so the next has none.
        @stanzas.rebuilds.map { Recipes::Edit.without_line(text, it.place) }
      end
    end
  end
end
