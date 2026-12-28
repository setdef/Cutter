# frozen_string_literal: true

require_relative "../bounded_aliases"
require_relative "../checkout_file"
require_relative "../settings_yaml"
require_relative "disk_file"
require_relative "printable"
require_relative "refusal"

module Cutter
  module CommandLine
    class WorkflowText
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
      end

      def to_s = @to_s ||= read

      def document
        # The reader Cutter reads settings with, since a workflow is the
        # caller's YAML too, but with the aliases that GitHub takes there.
        yaml = SettingsYaml.new(to_s, BoundedAliases)
        problem = yaml.problem
        return unread(problem) if problem

        Hash.try_convert(yaml.document).to_h
      end

      private

      def shown = Printable.name(@name)

      def read
        # A symbolic link could take the read outside the repository, to a
        # file that never ends.
        raise Refusal, "#{shown} #{format(LINKED, @command)}" if CheckoutFile.new(@root, @name).linked?

        DiskFile.new(File.join(@root, @name), @name).text
      end

      def unread(problem)
        return {} unless NAMES_CUTTER.match?(to_s)

        raise Refusal, "can't read #{shown}: #{problem}#{REASONS[@command]}"
      end
    end
  end
end
