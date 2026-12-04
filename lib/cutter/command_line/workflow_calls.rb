# frozen_string_literal: true

require_relative "input_moves"
require_relative "workflow_file"

module Cutter
  module CommandLine
    class WorkflowCalls
      # Where GitHub reads a repository's workflows.
      FOLDER = ".github/workflows"

      # A commit's full SHA, the pin Cutter's reference asks for.
      COMMIT = /\A\h{40}\z/

      def self.commit(refs) = (refs.first if refs.one? && refs.all?(COMMIT))

      def initialize(root)
        folder = File.join(root, FOLDER)
        names = Dir.glob("*.{yml,yaml}", base: folder).sort.map { "#{FOLDER}/#{it}" }
        @calls = names.flat_map { WorkflowFile.new(root, it).calls }
      end

      def none? = @calls.empty?

      def answering = @calls.find(&:release?)&.file

      def moves = InputMoves.new(@calls.flat_map(&:inputs))

      def pinned = WorkflowCalls.commit(@calls.map(&:ref).uniq)
    end
  end
end
