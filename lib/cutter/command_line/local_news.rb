# frozen_string_literal: true

require_relative "working_tree"

module Cutter
  module CommandLine
    class LocalNews
      class Release
        def self.of(tag) = tag.version&.then { new(it, tag.to_s) }

        def initialize(version, commit)
          @version = version
          @commit = commit
        end

        # @dynamic version, commit
        attr_reader :version, :commit
      end

      def initialize(project, tags)
        @project = project
        @tags = tags
      end

      def commit = WorkingTree::HERE

      def previous
        # The highest tag of the project before the next commit, by the rule of
        # a run: a pre-release's changes wait for its major version.
        tags = @tags.map { @project.tag(it) }.reject(&:prerelease?)
        tags.filter_map { Release.of(it) }.max_by(&:version)
      end
    end
  end
end
