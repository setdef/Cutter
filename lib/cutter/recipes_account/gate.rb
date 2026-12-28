# frozen_string_literal: true

require_relative "../command_line/refusal"
require_relative "gh"
require_relative "guard"
require_relative "login"
require_relative "rules"

module Cutter
  module RecipesAccount
    class Gate
      # The environment whose rules decide which runs may publish.
      OPEN = "the job in %<place>s names no environment, and then a workflow on any branch could publish; give it " \
             "environment: %<name>s, and run this again"

      def initialize(project, job, usual, program: "gh")
        environment = job.environment
        raise CommandLine::Refusal, format(OPEN, place: job.place, name: usual) if environment.empty?

        @project = project
        @environment = environment
        @gh = Gh.new(project.console.err, program:)
      end

      # @dynamic gh
      attr_reader :gh

      def open = Login.check(@gh)

      def task(repository)
        Guard.new(@gh, repository, @environment).task(Rules.new(@project.packages).to_a)
      end
    end
  end
end
