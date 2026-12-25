# frozen_string_literal: true

require "time"
require_relative "branch_ref"
require_relative "client"
require_relative "new_tag"

module Cutter
  module GitHub
    class RecordClient < Client
      def initialize(connection, repository, run_id, app)
        super(connection, repository, run_id)
        @app = app
      end

      def published_at(tag) = get("releases/tags/#{tag}").found_json&.then { Time.iso8601(it.fetch("published_at")) }

      def app? = @app.given?

      def app_problem = @app.problem

      def app_credentials = @app

      def branch_with_app(name) = BranchRef.new(@app.connection, repository, name)

      def create_tag(name, commit) = NewTag.new(connection, repository).create(name, commit)

      def create_tag_with_app(name, commit)
        NewTag.new(connection, repository, -> { @app.connection }).create(name, commit)
      end
    end
  end
end
