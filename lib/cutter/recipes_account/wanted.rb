# frozen_string_literal: true

require_relative "../command_line/refusal"
require_relative "setup"

module Cutter
  module RecipesAccount
    class Wanted
      # The value of a job's secret that names one of the repository's.
      SECRET = /\A\$\{\{\s*secrets\.(?<name>[A-Za-z_]\w*)\s*\}\}\z/
      # A repository's owner and name.
      REPOSITORY = %r{\A[\w.-]+/[\w.-]+\z}

      def initialize(job, kind)
        @job = job
        @kind = kind
        # What the job lacks shows before anything asks the network.
        @secret = named
      end

      def workflow = @job.workflow

      def setup(project)
        Setup.new(channel: @kind.channel, project:, repository: repository(project.split("/").fetch(0)),
                  environment: @job.environment, secret: @secret)
      end

      private

      def named
        key = @kind.key
        SECRET.match(@job.given("secrets", key))&.[](:name) ||
          raise(CommandLine::Refusal, "the job in #{@job.place} passes no secret of yours as #{key}; give it " \
                                      "#{key}: ${{ secrets.#{@kind.secret} }} under secrets:, and run this again")
      end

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
