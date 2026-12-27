# frozen_string_literal: true

require_relative "../changelog"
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

      def initialize(project, tags, tree)
        @project = project
        @tags = tags
        @changelog = Changelog.new(tree.file(project.changelog, WorkingTree::HERE).to_s)
      end

      def commit = WorkingTree::HERE

      def previous = releases.first

      def written = releases.find { @tags.held.include?(it.commit) || @changelog.released?(it.version) }

      private

      def releases
        # The project's tags before the next commit, the highest first, by the
        # rule of a run: a pre-release's changes wait for its major version.
        tags = @tags.names.map { @project.tag(it) }.reject(&:prerelease?)
        tags.filter_map { Release.of(it) }.sort_by(&:version).reverse
      end
    end
  end
end
