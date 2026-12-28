# frozen_string_literal: true

require_relative "../command_line/named_secret"
require_relative "../command_line/refusal"
require_relative "setup"

module Cutter
  module RecipesAccount
    class Wanted
      # A repository's owner and name.
      REPOSITORY = %r{\A[\w.-]+/[\w.-]+\z}

      def initialize(job, kind)
        @job = job
        @kind = kind
        # What the job lacks shows before anything asks the network.
        @secret = CommandLine::NamedSecret.new(job, kind.key, kind.secret).name
      end

      def workflow = @job.workflow

      def setup(project)
        Setup.new(channel: @kind.channel, project:, repository: repository(project.split("/").fetch(0)),
                  environment: @job.environment, secret: @secret, unwritten: [])
      end

      private

      def repository(owner)
        given = @job.given("with", @kind.place)
        usual = "#{owner}/#{@kind.repository}"
        return usual if given.empty?

        REPOSITORY.match?(given) ? given : raise(CommandLine::Refusal, unfit(given, usual))
      end

      def unfit(given, usual)
        "the #{@kind.place} of the job in #{@job.place}, #{given.inspect}, is no owner and name of a repository, " \
          "such as #{usual}"
      end
    end
  end
end
