# frozen_string_literal: true

require_relative "packages_layout"
require_relative "printable"
require_relative "question"
require_relative "refusal"
require_relative "sole_layout"
require_relative "survey"
require_relative "usage_error"

module Cutter
  module CommandLine
    class LayoutChoice
      def initialize(answers, repository, console)
        @answers = answers
        @repository = repository
        @console = console
        @survey = nil
      end

      def settings(answering)
        return layout.settings unless answering
        return {} unless given

        # The workflows' inputs say what the repository releases today, and
        # init moves them; a flag that says otherwise would change it.
        raise UsageError, "#{Printable.name(answering)} calls Cutter's release or version workflow, whose inputs " \
                          "say what the repository releases; leave out --changelog and --package"
      end

      private

      def layout = given || plain || asked

      def survey = @survey ||= Survey.new(@repository.files, @repository.tags)

      def given
        changelog = @answers.changelog
        packages = PackagesLayout.given(@answers.packages)
        raise UsageError, "--changelog is for one project and --package for packages; #{Question::ANSWERS}" if
          changelog && packages

        changelog ? SoleLayout.new(changelog) : packages
      end

      def plain = (survey.sole if survey.plain?)

      def asked
        # clig.dev: prompt only when standard input is a terminal, and never
        # with --no-input.
        raise Refusal, "#{survey.described}, so it may release packages apart; #{Question::ANSWERS}" if
          @answers.no_input? || !@console.input.tty?

        Question.new(@console, survey).answer
      end
    end
  end
end
