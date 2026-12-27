# frozen_string_literal: true

require_relative "../release_tag"
require_relative "../unpublishable"
require_relative "release"

module Cutter
  module Recipes
    class Releases
      def initialize(project, files)
        @project = project
        @files = files
      end

      # @dynamic project
      attr_reader :project

      def prefixes
        # The tag prefix of each package that has a published release.
        found = @files.tags.select { ReleaseTag.find(it) }
        found.map { it.sub(/v?#{ReleaseTag::VERSION}\z/o, "") }.uniq
      end

      def older(tag) = tag.earlier(@files.tags).map { Release.new(@project, it, []) }

      def find(tag)
        found = @files.of(tag.to_s) or raise Unpublishable, "GitHub has no published release of #{tag}"
        Release.new(@project, tag, found)
      end
    end
  end
end
