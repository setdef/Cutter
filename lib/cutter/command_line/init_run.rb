# frozen_string_literal: true

require_relative "../settings_text"
require_relative "../unusable_settings"
require_relative "draft"
require_relative "init_answer"
require_relative "layout_choice"
require_relative "outcomes"
require_relative "replaced_settings"
require_relative "repository"
require_relative "target_choice"
require_relative "usage_error"
require_relative "workflow_calls"

module Cutter
  module CommandLine
    class InitRun
      def self.for(build)
        lambda do |operands, options, console|
          raise UsageError, "init takes no FILE; name the file to write with --config FILE" if operands.any?

          new(options, console, build)
        end
      end

      def initialize(options, console, build)
        @options = options
        @console = console
        @build = build
        @repository = Repository.new(options.directory, console.trace(options), "init")
      end

      def answer
        target = TargetChoice.new(@options, @repository).target
        draft = drafted(target)
        InitAnswer.new(draft, put(target, draft)).write(@console.out, @options)
        0
      end

      private

      def put(target, draft) = Outcomes.of(@options, target.name, checked(draft, target)).tap { it.put(target) }

      def drafted(target)
        Draft.new(WorkflowCalls.new(@repository.root), LayoutChoice.new(@options.answers, @repository, @console),
                  @build.pin(@console.trace(@options)), ReplacedSettings.new(target).others)
      end

      def checked(draft, target)
        name = target.name
        reason = draft.unwritten
        raise Unwritten, "wrote no #{name}: #{reason}" if reason

        usable(draft.text, name)
      end

      def usable(text, name)
        # The workflows' own check, so that init never writes a file they
        # would stop on.
        case (settings = SettingsText.new(text).settings)
        when UnusableSettings then raise Refusal, "can't write #{name}: #{settings.problem}"
        else text
        end
      end
    end
  end
end
