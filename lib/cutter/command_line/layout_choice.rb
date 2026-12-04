# frozen_string_literal: true

require_relative "packages_layout"
require_relative "question"
require_relative "refusal"
require_relative "sole_layout"
require_relative "usage_error"

module Cutter
  module CommandLine
    class LayoutChoice
      def initialize(options, survey, console)
        @options = options
        @survey = survey
        @console = console
      end

      def layout = given || plain || asked

      private

      def given
        changelog = @options.changelog
        packages = PackagesLayout.given(@options.packages)
        raise UsageError, "--changelog is for one project and --package for packages; #{Question::ANSWERS}" if
          changelog && packages

        changelog ? SoleLayout.new(changelog) : packages
      end

      def plain = (@survey.sole if @survey.plain?)

      def asked
        # clig.dev: prompt only when standard input is a terminal, and never
        # with --no-input.
        raise Refusal, "#{@survey.described}, so it may release packages apart; #{Question::ANSWERS}" if
          @options.no_input? || !@console.input.tty?

        Question.new(@console, @survey).answer
      end
    end
  end
end
