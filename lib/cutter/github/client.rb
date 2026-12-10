# frozen_string_literal: true

require "uri"
require_relative "../job"
require_relative "branch_ref"
require_relative "draft"
require_relative "drafts"
require_relative "repository"
require_relative "run_jobs"
require_relative "workflow_folder"

module Cutter
  module GitHub
    class Client < Repository
      def initialize(connection, repository, run_id)
        super(connection, repository)
        @run_id = run_id
      end

      def jobs = run_jobs(@run_id)

      def run_jobs(run) = RunJobs.new(connection, repository, run).all.map { RunJobs.job(it) }

      def artifact_uploaded?(name)
        get("actions/runs/#{@run_id}/artifacts?#{URI.encode_www_form(name:)}").json.fetch("total_count").positive?
      end

      def release?(tag) = get("releases/tags/#{tag}").found?

      def branch(name) = BranchRef.new(connection, repository, name)

      def workflows_differ?(commit) = WorkflowFolder.new(connection, repository).differs?(commit)

      def discard_drafts(tag) = Drafts.new(connection, repository, tag).discard

      def publish_release(tag:, page:, assets:, prerelease: false, &)
        # A draft takes its assets before anyone can see it, and so does a
        # repository whose releases GitHub keeps immutable once published. No
        # target_commitish: GitHub refuses one from the run's token at a commit
        # whose workflow files differ from the default branch's.
        # A request for a release that isn't a prerelease says nothing of it,
        # as before.
        marks = prerelease ? { prerelease: true } : {}
        draft = call("POST", "releases", tag_name: tag, name: page.title, body: page.notes, draft: true, **marks)
        Draft.new(connection, repository, draft).release(assets, &)
      end
    end
  end
end
