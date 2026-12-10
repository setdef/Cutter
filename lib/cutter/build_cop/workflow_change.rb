# frozen_string_literal: true

require_relative "changed_files"
require_relative "verbatim"

module Cutter
  module BuildCop
    class WorkflowChange
      def initialize(path)
        @path = path
      end

      def to_s = "changes #{Verbatim.new(@path)}"

      def in_brief = "changes a workflow file"

      class Unlisted
        def to_s
          "may change a workflow file, since it changes #{ChangedFiles::SHOWN} files or more, the most GitHub " \
            "lists, and none of the #{ChangedFiles::SHOWN} listed is one"
        end

        def in_brief = "may change a workflow file"
      end
    end
  end
end
