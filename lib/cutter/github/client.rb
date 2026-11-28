# frozen_string_literal: true

require "uri"
require_relative "../job"
require_relative "connection"
require_relative "tags"

module Cutter
  module GitHub
    class Client
      def initialize(connection, repository, run_id)
        @connection = connection
        @repository = "repos/#{repository}"
        @run_id = run_id
        @tags = Tags.new(connection, @repository)
      end

      def problem = @connection.problem

      def jobs
        pages = get("actions/runs/#{@run_id}/jobs?filter=latest&per_page=100").pages(@connection)
        pages.flat_map { |page| page.fetch("jobs") }.map do |job|
          Job.new(job.fetch("id"), job.fetch("name"), job["conclusion"])
        end
      end

      def artifact_uploaded?(name)
        get("actions/runs/#{@run_id}/artifacts?#{URI.encode_www_form(name:)}").json.fetch("total_count").positive?
      end

      def release?(tag) = get("releases/tags/#{tag}").found?

      def annotated_tag?(tag) = @tags.annotated?(tag)

      def tag_commit(tag) = @tags.commit(tag)

      def publish_release(tag:, title:, assets:)
        # A draft takes its assets before anyone can see it, and so does a
        # repository whose releases GitHub keeps immutable once published.
        draft = call("POST", "releases", tag_name: tag, name: title, draft: true)
        upload_url = draft.fetch("upload_url").sub(/\{.*\}\z/, "")
        assets.each { |name, path| @connection.upload("#{upload_url}?#{URI.encode_www_form(name:)}", path).json }
        call("PATCH", "releases/#{draft.fetch('id')}", draft: false)
      end

      private

      def get(path) = @connection.request("GET", "#{@repository}/#{path}")

      def call(method, path, **body) = @connection.request(method, "#{@repository}/#{path}", body:).json
    end
  end
end
