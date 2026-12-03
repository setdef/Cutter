# frozen_string_literal: true

require_relative "branch_ref"
require_relative "client"

module Cutter
  module GitHub
    class RecordClient < Client
      def initialize(connection, repository, run_id, app)
        super(connection, repository, run_id)
        @app = app
      end

      def app? = @app.given?

      def app_problem = @app.problem

      def branch_with_app(name) = BranchRef.new(@app.connection, repository, name)

      def create_tag_with_app(name, commit, message)
        NewTag.new(connection, repository).create(name, commit, message, -> { @app.connection })
      end
    end
  end
end
