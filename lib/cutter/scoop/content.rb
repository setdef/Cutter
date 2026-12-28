# frozen_string_literal: true

require_relative "../version_spelling"
require_relative "section"

module Cutter
  module Scoop
    class Content
      def initialize(root)
        @root = root
      end

      def sources_of(release) = sections.flat_map { it.sources_of(release) }

      def stated = [VersionSpelling::SEMVER.read(version&.text.to_s)].compact

      def edits(release)
        found = sources_of(release)
        before = found.map(&:version)
        found.flat_map { it.edits(release) } + versions(release) +
          sections.flat_map { it.folder_edits(release, before) }
      end

      private

      def sections
        root = @root or return []
        # What Scoop reads for one kind of computer is under architecture.
        computers = root["architecture"]&.value
        [root, *(computers.values if computers.is_a?(Hash))].map { Section.new(it) }
      end

      def versions(release)
        # Scoop compares this one to tell whether there is something new.
        version&.restated { release.version.to_s } || []
      end

      def version = @root&.[]("version")
    end
  end
end
