# frozen_string_literal: true

require_relative "../recipes/address"
require_relative "../recipes/source"

module Cutter
  module Scoop
    class Section
      UNPAIRED = "has no hash"

      def initialize(node)
        @node = node
      end

      def sources_of(release)
        hashes = strings("hash")
        # The hash of an address is at its place in the list of hashes.
        found = strings("url").each_with_index.filter_map do |url, place|
          url && Recipes::Source.of(url, hashes[place], UNPAIRED)
        end
        found.select { it.of?(release) }
      end

      def folder_edits(release, before)
        # An archive's top folder may have the version in its name.
        renamed = ->(name) { release.renamed_all(name, before) }
        strings("extract_dir").compact.flat_map { it.restated(&renamed) }
      end

      private

      def strings(key) = (@node[key]&.items || []).map { it if it.value.is_a?(String) }
    end
  end
end
