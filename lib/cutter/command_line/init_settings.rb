# frozen_string_literal: true

require_relative "../branch_names"
require_relative "../settings_file"
require_relative "layout_choice"
require_relative "local_projects"
require_relative "local_trunk"
require_relative "usage_error"
require_relative "written_file"
require_relative "written_settings"

module Cutter
  module CommandLine
    class InitSettings
      def initialize(answers, repository, schema)
        @answers = answers
        @repository = repository
        @schema = schema
        @there = WrittenFile.new(repository.root, SettingsFile::PATH, "")
      end

      def file(console) = @there.there? ? kept : made(console)

      def trunk
        there = @there.there?
        (there ? LocalProjects.new(root).settings.branches : BranchNames.read(local_trunk)).trunk
      end

      private

      def root = @repository.root

      def local_trunk = LocalTrunk.new(@repository.branches).settings

      def made(console)
        settings = { **local_trunk, **LayoutChoice.new(@answers, @repository, console).settings }
        WrittenFile.new(root, SettingsFile::PATH, WrittenSettings.new(settings, @schema).usable)
      end

      def kept
        return @there unless @answers.changelog || @answers.packages.any?

        raise UsageError, "#{@there.name} is there already, so say there what the repository releases, and leave out " \
                          "--changelog and --package"
      end
    end
  end
end
