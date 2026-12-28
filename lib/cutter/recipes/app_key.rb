# frozen_string_literal: true

require_relative "../concealed"
require_relative "../github/app"
require_relative "../github/app_token"
require_relative "../github/error"
require_relative "../github/installation"
require_relative "../unpublishable"

module Cutter
  module Recipes
    class AppKey
      include Concealed

      # The recipes' repository has no workflow that Cutter changes.
      PERMISSIONS = { contents: "write" }.freeze
      MISSING = "the job got no GitHub App; give it app-id, app-environment, and the app-private-key secret"
      REFUSED = "git push failed; the log has git's words"

      # What pushes to one repository.
      Grant = Data.define(:app, :token, :repository)

      class Grant
        include Concealed

        # @dynamic app, token, repository

        def with(&)
          problem = app.problem
          raise Unpublishable, problem || MISSING if problem || !app.given?

          ready
          token.with(&)
        end

        private

        def ready
          token.minted
        rescue GitHub::Rejected
          raise Unpublishable, "your GitHub App can't push to #{repository}; install it there, with Contents read " \
                               "and write", cause: nil
        end
      end

      def initialize(env, pem, job, streams)
        @env = env
        @app = GitHub::App.new(env.fetch("CUTTER_APP_ID"), pem, Time, reader: "the #{job} job")
        @step, @log = streams
      end

      def of(repository)
        installation = GitHub::Installation.new(@app, @env.fetch("GITHUB_API_URL"), repository, @log,
                                                permissions: PERMISSIONS)
        Grant.new(@app, GitHub::AppToken.new(@app, installation, @env.fetch("GITHUB_SERVER_URL"), @step), repository)
      end
    end
  end
end
