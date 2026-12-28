# frozen_string_literal: true

require_relative "../github/connection"
require_relative "../github/issue_tracker"
require_relative "../github/published_files"
require_relative "../issues"
require_relative "app_key"
require_relative "place"
require_relative "releases"
require_relative "repositories"

module Cutter
  module Recipes
    class Remote
      def initialize(env, input, log)
        # The run's token is the first line of the input, and the App's key the
        # lines after it.
        token, @pem = input.split("\n", 2)
        @env = env
        @log = log
        @connection = GitHub::Connection.new(env.fetch("GITHUB_API_URL"), token.to_s.strip, log)
      end

      def project = @env.fetch("GITHUB_REPOSITORY")

      def recipes_repository(given, usual)
        given.empty? ? "#{@env.fetch('GITHUB_REPOSITORY_OWNER')}/#{usual}" : given
      end

      def repositories = Repositories.new(@connection, @env.fetch("GITHUB_SERVER_URL"), @log)

      def releases = Releases.new(project, GitHub::PublishedFiles.new(@connection, project))

      def desk(step) = Issues.ci_desk(@env, GitHub::IssueTracker.new(@connection, project), step)

      def key(job, step) = AppKey.new(@env, @pem.to_s, job, [step, @log])
    end
  end
end
