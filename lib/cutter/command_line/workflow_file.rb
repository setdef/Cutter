# frozen_string_literal: true

require_relative "../checkout_file"
require_relative "../settings_yaml"
require_relative "cutter_call"
require_relative "disk_file"
require_relative "printable"
require_relative "refusal"

module Cutter
  module CommandLine
    class WorkflowFile
      # Text that names one of Cutter's workflows, wherever it is in a file.
      NAMES_CUTTER = %r{(?i:setdef/cutter)/\.github/workflows/}

      # Why cutter init reads no workflow at a path, after the path.
      LINKED = "is a symbolic link, or is in a folder that is one, and cutter init reads no workflow through one"

      def self.parsed(text)
        # The reader Cutter reads settings with, by YAML 1.2's core schema,
        # since a workflow is the caller's YAML too.
        yaml = SettingsYaml.new(text)
        problem = yaml.problem
        [problem, problem ? {} : jobs(yaml.document)]
      end

      def self.jobs(document)
        jobs = document["jobs"] if document.is_a?(Hash)
        jobs.is_a?(Hash) ? jobs : {}
      end

      def initialize(root, name)
        @root = root
        @name = name
      end

      def calls
        # A symbolic link could take the read outside the repository, to a
        # file that never ends.
        raise Refusal, "#{Printable.name(@name)} #{LINKED}" if CheckoutFile.new(@root, @name).linked?

        jobs = document(DiskFile.new(File.join(@root, @name), @name).text)
        jobs.filter_map { |id, job| CutterCall.of(@name, id.to_s, job) }
      end

      private

      def document(text)
        problem, jobs = WorkflowFile.parsed(text)
        problem ? unread(text, problem) : jobs
      end

      def unread(text, problem)
        return {} unless NAMES_CUTTER.match?(text)

        raise Refusal, "can't read #{Printable.name(@name)}: #{problem}; cutter init reads each workflow that " \
                       "names Cutter's for the inputs to move"
      end
    end
  end
end
