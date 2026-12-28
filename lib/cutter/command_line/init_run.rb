# frozen_string_literal: true

require_relative "cop_lines"
require_relative "init_json"
require_relative "init_settings"
require_relative "init_text"
require_relative "job_lines"
require_relative "repository"
require_relative "set_up"
require_relative "shown_set_up"
require_relative "test_workflow"
require_relative "usage_error"
require_relative "written_file"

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
        # What the settings need of a person comes before what the workflow
        # does.
        answers = @options.answers
        settings = InitSettings.new(answers, @repository, @pin.schema)
        file = settings.file(@console)
        with(file, TestWorkflow.new(root, settings.trunk, @console, answers).file)
      end

      def with(settings, workflow)
        build_cop = WrittenFile.new(root, CopLines::NAME, CopLines.new(@pin, workflow).text)
        (@options.dry_run? ? ShownSetUp : SetUp).new([settings, build_cop], JobLines.new(@pin, workflow))
      end
    end
  end
end
