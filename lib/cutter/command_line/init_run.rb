# frozen_string_literal: true

require_relative "draft"
require_relative "init_answer"
require_relative "layout_choice"
require_relative "local_trunk"
require_relative "named_choice"
require_relative "outcomes"
require_relative "repository"
require_relative "target_choice"
require_relative "usable_text"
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
        draft = drafted
        InitAnswer.new(draft, put(target, draft)).write(@console.out, @options)
        0
      end

      private

      def put(target, draft)
        Outcomes.of(@options, target.name, UsableText.new(draft, target).to_s).tap { it.put(target) }
      end

      def drafted
        Draft.new(WorkflowCalls.new(@repository.root), choice, @build.pin(@console.trace(@options)))
      end

      def choice
        NamedChoice.new(LayoutChoice.new(@options.answers, @repository, @console),
                        LocalTrunk.new(@repository.branches))
      end
    end
  end
end
