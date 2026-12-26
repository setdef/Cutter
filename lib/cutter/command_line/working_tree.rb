# frozen_string_literal: true

require_relative "disk_tree"

module Cutter
  module CommandLine
    class WorkingTree
      # What stands for the commit of the files as they are on disk.
      HERE = "the working tree"

      def initialize(repository)
        @repository = repository
      end

      def tree(commit) = at(commit).paths

      def file(path, commit) = at(commit).text(path)

      def commits(_base, _head) = []

      private

      def at(commit) = commit == HERE ? DiskTree.new(@repository) : @repository.tagged(commit)
    end
  end
end
