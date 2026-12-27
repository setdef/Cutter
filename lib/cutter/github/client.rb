# frozen_string_literal: true

require "uri"
require_relative "commit_reads"
require_relative "comparisons"
require_relative "drafts"
require_relative "history_reads"
require_relative "repository"
require_relative "run_questions"
require_relative "workflow_folder"

module Cutter
  module GitHub
    class Client < Repository
      include CommitReads
      include Comparisons
      include HistoryReads
      include RunQuestions

      def initialize(connection, repository, run_id)
        super(connection, repository)
        @run_id = run_id
      end

      def artifact_uploaded?(name)
        get("actions/runs/#{@run_id}/artifacts?#{URI.encode_www_form(name:)}").json.fetch("total_count").positive?
      end

      def allowance = connection.allowance

      def release?(tag) = get("releases/tags/#{tag}").found?

      def workflows_differ?(commit) = WorkflowFolder.new(connection, repository).differs?(commit)

      def discard_drafts(tag) = drafts(tag).discard

      def publish_release(tag:, page:, assets:, &) = drafts(tag).create(page).release(assets, page.latest?, &)

      private

      def drafts(tag)
        # The release's tag is out by now, and without a release it would use
        # its version up.
        Drafts.new(@patient ||= connection.patient, repository, tag)
      end
    end
  end
end
