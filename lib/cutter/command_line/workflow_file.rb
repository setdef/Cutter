# frozen_string_literal: true

require_relative "job_lines"
require_relative "push_trigger"
require_relative "workflow_text"

module Cutter
  module CommandLine
    class WorkflowFile
      def initialize(root, name, command)
        @name = name
        @source = WorkflowText.new(root, name, command)
        @document = nil
      end

      # @dynamic name
      attr_reader :name

      def text = @source.to_s

      def document = @document ||= @source.document

      def jobs = Hash.try_convert(document["jobs"]).to_h.select { |_, job| job.is_a?(Hash) }

      def cutters? = jobs.each_value.any? { JobLines.kind(it) }

      def title
        # GitHub calls a workflow without a name by its path.
        given = document["name"]
        given.is_a?(String) ? given : @name
      end

      def tests?(trunk)
        # YAML 1.1 reads the key `on` as true.
        given = document.fetch(true) { document["on"] }
        return Array(given).include?("push") unless given.is_a?(Hash)

        given.key?("push") && PushTrigger.new(given["push"]).for?(trunk)
      end
    end
  end
end
