# frozen_string_literal: true

require_relative "../tag"
require_relative "input_moves"
require_relative "workflow_file"

module Cutter
  module CommandLine
    class WorkflowCalls
      # Where GitHub reads a repository's workflows.
      FOLDER = ".github/workflows"

      # A commit's full SHA, or a release's tag. A branch, such as trunk, moves
      # on from the Cutter the workflows ran.
      FIXED = /\A(?:\h{40}\z|#{Tag::VERSION})/

      def self.fixed(refs) = (refs.first if refs.one? && refs.all?(FIXED))

      def self.names(root) = Dir.glob("*.{yml,yaml}", base: File.join(root, FOLDER)).sort.map { "#{FOLDER}/#{it}" }

      def initialize(root)
        @calls = WorkflowCalls.names(root).flat_map { WorkflowFile.new(root, it).calls }
      end

      def none? = @calls.empty?

      def answering = @calls.find(&:release?)&.file

      def moves = InputMoves.new(@calls.flat_map(&:inputs))

      def pinned = WorkflowCalls.fixed(@calls.map(&:ref).uniq)
    end
  end
end
