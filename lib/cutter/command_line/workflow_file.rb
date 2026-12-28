# frozen_string_literal: true

require_relative "../bounded_aliases"
require_relative "../checkout_file"
require_relative "../settings_yaml"
require_relative "cutter_call"
require_relative "disk_file"
require_relative "printable"
require_relative "refusal"

module Cutter
  module CommandLine
    class WorkflowFile
      # Text that names one of Cutter's workflows, or its action for PyPI,
      # wherever it is in a file.
      NAMES_CUTTER = %r{(?i:setdef/cutter)/(?:\.github/workflows/|pypi@)}

      # Why a command reads no workflow at a path, after the path, with the
      # command's name in place of %s.
      LINKED = "is a symbolic link, or is in a folder that is one, and cutter %s reads no workflow through one"

      # What each command reads a workflow for, by the command's name.
      SOUGHT = { "connect" => "the job that publishes", "init" => "the inputs to move" }.freeze

      def self.parsed(text)
        # The reader Cutter reads settings with, since a workflow is the
        # caller's YAML too, but with the aliases that GitHub takes there.
        yaml = SettingsYaml.new(text, BoundedAliases)
        problem = yaml.problem
        [problem, problem ? {} : jobs(yaml.document)]
      end

      def self.jobs(document)
        jobs = document["jobs"] if document.is_a?(Hash)
        jobs.is_a?(Hash) ? jobs : {}
      end

      def initialize(root, name, command = "init")
        @root = root
        @name = name
        @command = command
      end

      def calls = jobs.filter_map { |id, job| CutterCall.of(@name, id.to_s, job) }

      def jobs
        # A symbolic link could take the read outside the repository, to a
        # file that never ends.
        raise Refusal, "#{Printable.name(@name)} #{format(LINKED, @command)}" if CheckoutFile.new(@root, @name).linked?

        document(DiskFile.new(File.join(@root, @name), @name).text)
      end

      private

      def document(text)
        problem, jobs = WorkflowFile.parsed(text)
        problem ? unread(text, problem) : jobs
      end

      def unread(text, problem)
        return {} unless NAMES_CUTTER.match?(text)

        raise Refusal, "can't read #{Printable.name(@name)}: #{problem}; cutter #{@command} reads each workflow " \
                       "that names Cutter's for #{SOUGHT.fetch(@command)}"
      end
    end
  end
end
