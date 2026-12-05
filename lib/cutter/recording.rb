# frozen_string_literal: true

require_relative "branch_changelog"
require_relative "branch_commit"
require_relative "commit_tries"
require_relative "push_answer"
require_relative "record_again"
require_relative "record_change"

module Cutter
  class Recording
    def initialize(checkout:, path:, record:, command:, log:)
      @changelog = BranchChangelog.new(checkout:, path:, record:, log:)
      change = RecordChange.new(changelog: @changelog, command:, folder: checkout.folder)
      @tag = record.tag
      message = "chore: record #{@tag} in the changelog"
      @tries = CommitTries.new(BranchCommit.new(checkout:, change:, message:))
      @checkout = checkout
    end

    def problem
      case (result = @tries.result)
      when String then result
      when PushAnswer::RACED then RecordAgain.to("#{branch} moved under every try to record #{@tag}")
      end
    end

    def pushed? = @tries.last == BranchCommit::PUSHED

    def later?
      # A push that failed may not fail again, so a later run records it.
      @tries.last == PushAnswer::FAILED
    end

    def branch = @checkout.branch

    def doubt = @changelog.doubt

    def commit = @checkout.tip
  end
end
