# frozen_string_literal: true

require_relative "../bounded_aliases"
require_relative "../checkout_file"
require_relative "../settings_yaml"
require_relative "disk_file"
require_relative "job_lines"
require_relative "printable"
require_relative "push_trigger"
require_relative "refusal"

module Cutter
  module CommandLine
    class WorkflowFile
      # Text that names one of Cutter's workflows, or its action for PyPI,
      # wherever it is in a file. GitHub reads an owner's and a repository's
      # name in any case.
      NAMES_CUTTER = %r{(?i:setdef/cutter)/(?:\.github/workflows/|pypi@)}
      # Why a command reads no workflow at a path, after the path, with the
      # command's name in place of %s.
      LINKED = "is a symbolic link, or is in a folder that is one, and cutter %s reads no workflow through one"
      # Why a command needs a workflow that it can't read, where the person may
      # not expect it to look there.
      REASONS = {
        "connect" => "; cutter connect reads each workflow that names Cutter's for the job that publishes"
      }.freeze

      def initialize(root, name, command)
        @root = root
        @name = name
        @command = command
        @document = nil
      end

      # @dynamic name
      attr_reader :name

      def text = @text ||= read

      def document = @document ||= parsed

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

      private

      def read
        # A symbolic link could take the read outside the repository, to a
        # file that never ends.
        raise Refusal, "#{Printable.name(@name)} #{format(LINKED, @command)}" if CheckoutFile.new(@root, @name).linked?

        DiskFile.new(File.join(@root, @name), @name).text
      end

      def parsed
        # The reader Cutter reads settings with, since a workflow is the
        # caller's YAML too, but with the aliases that GitHub takes there.
        yaml = SettingsYaml.new(text, BoundedAliases)
        problem = yaml.problem
        return unread(problem) if problem

        Hash.try_convert(yaml.document).to_h
      end

      def unread(problem)
        return {} unless NAMES_CUTTER.match?(text)

        raise Refusal, "can't read #{Printable.name(@name)}: #{problem}#{REASONS[@command]}"
      end
    end
  end
end
