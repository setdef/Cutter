# frozen_string_literal: true

require_relative "choices"
require_relative "refusal"

module Cutter
  module CommandLine
    class Question
      # The flags that answer the question instead.
      ANSWERS = "pass --changelog PATH for one project, or --package PREFIX=CHANGELOG for each package"

      def initialize(console, survey)
        @console = console
        @survey = survey
        @choices = Choices.new(survey.choices)
      end

      def answer
        described = @survey.described
        raise Refusal, "#{described}, and cutter init can't name its packages; #{ANSWERS}" if @choices.none?

        @console.err.print("#{described.sub(/\Athe/, 'The')}:\n#{@survey.changelogs}Does it release\n" \
                           "#{@choices.listed}#{@choices.prompt}")
        chosen
      end

      private

      def chosen = @choices.pick(reply) || @console.err.print(@choices.prompt).then { chosen }

      def reply = @console.input.gets || ended

      def ended
        # The person's line never ended, so the refusal starts one of its own.
        @console.err.puts
        raise Refusal, "it got no answer; #{ANSWERS}"
      end
    end
  end
end
