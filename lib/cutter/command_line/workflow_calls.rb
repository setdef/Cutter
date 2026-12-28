# frozen_string_literal: true

require_relative "workflow_file"

module Cutter
  module CommandLine
    module WorkflowCalls
      # Where GitHub reads a repository's workflows.
      FOLDER = ".github/workflows"

      def self.names(root) = Dir.glob("*.{yml,yaml}", base: File.join(root, FOLDER)).sort.map { "#{FOLDER}/#{it}" }

      def self.of(root, command) = names(root).map { WorkflowFile.new(root, it, command) }
    end
  end
end
