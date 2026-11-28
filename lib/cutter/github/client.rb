# frozen_string_literal: true

require "uri"
require_relative "../job"
require_relative "draft"
require_relative "drafts"
require_relative "repository"

module Cutter
  module GitHub
    class Client < Repository
      def initialize(connection, repository, run_id)
        super(connection, repository)
        @run_id = run_id
      end

      def problem = connection.problem

      def jobs
        pages = get("actions/runs/#{@run_id}/jobs?filter=latest&per_page=100").pages(connection)
        pages.flat_map { |page| page.fetch("jobs") }.map do |job|
          Job.new(job.fetch("id"), job.fetch("name"), job["conclusion"])
        end
      end

      def artifact_uploaded?(name)
        get("actions/runs/#{@run_id}/artifacts?#{URI.encode_www_form(name:)}").json.fetch("total_count").positive?
      end

      def release?(tag) = get("releases/tags/#{tag}").found?

      def discard_drafts(tag) = Drafts.new(connection, repository, tag).discard

      def start_workflow(workflow, branch)
        path = "#{repository}/actions/workflows/#{URI.encode_uri_component(workflow)}/dispatches"
        connection.request("POST", path, body: { ref: branch }).check
      end

      def publish_release(tag:, page:, assets:, &)
        # A draft takes its assets before anyone can see it, and so does a
        # repository whose releases GitHub keeps immutable once published.
        draft = call("POST", "releases", tag_name: tag, name: page.title, body: page.notes, draft: true)
        Draft.new(connection, repository, draft).release(assets, &)
      end
    end
  end
end
