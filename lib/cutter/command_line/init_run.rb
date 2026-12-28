# frozen_string_literal: true

require_relative "../branch_names"
require_relative "../settings_file"
require_relative "cop_lines"
require_relative "init_json"
require_relative "init_text"
require_relative "job_lines"
require_relative "layout_choice"
require_relative "local_projects"
require_relative "local_trunk"
require_relative "refusal"
require_relative "repository"
require_relative "set_up"
require_relative "shown_set_up"
require_relative "test_workflow"
require_relative "usage_error"
require_relative "written_file"
require_relative "written_settings"

module Cutter
  module CommandLine
    class InitRun
      def self.for(build)
        lambda do |operands, options, console|
          raise UsageError, "init takes no FILE; name your workflow with --workflow FILE" if operands.any?

          new(options, console, build)
        end
      end

      def initialize(options, console, build)
        @options = options
        @console = console
        trace = console.trace(options)
        @repository = Repository.new(options.directory, trace, "init")
        @pin = build.pin(trace)
      end

      def answer
        # Every question and check comes before the first file.
        made = set_up
        made.put
        made.tell(view)
        0
      end

      private

      def view
        out = @console.out
        @options.format == "json" ? InitJson.new(out) : InitText.new(out, @options.quiet?)
      end

      def root = @repository.root

      def set_up
        settings = settings_file
        workflow = TestWorkflow.new(root, trunk(settings), @console, @options.answers).file
        build_cop = WrittenFile.new(root, CopLines::NAME, CopLines.new(@pin, workflow).text)
        (@options.dry_run? ? ShownSetUp : SetUp).new([settings, build_cop], JobLines.new(@pin, workflow))
      end

      def settings_file
        name = SettingsFile::PATH
        there = WrittenFile.new(root, name, "")
        return already(there) if there.there?

        settings = { **local_trunk, **layout.settings }
        WrittenFile.new(root, name, WrittenSettings.new(settings, @pin.schema).usable)
      end

      def already(there)
        answers = @options.answers
        return there unless answers.changelog || answers.packages.any?

        raise UsageError, "#{there.name} is there already, so say there what the repository releases, and leave out " \
                          "--changelog and --package"
      end

      def layout = LayoutChoice.new(@options.answers, @repository, @console)

      def local_trunk = LocalTrunk.new(@repository.branches).settings

      def trunk(settings)
        # A settings file that is there already has no text here.
        (settings.text.empty? ? LocalProjects.new(root).settings.branches : BranchNames.read(local_trunk)).trunk
      end
    end
  end
end
