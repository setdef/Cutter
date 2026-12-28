# frozen_string_literal: true

require_relative "branch_changelog"
require_relative "branch_commit"
require_relative "commit_tries"
require_relative "cutter_commit"
require_relative "push_answer"
require_relative "record_again"

module Cutter
  class Recording
    def initialize(checkout:, path:, record:, log:)
      @branch = checkout.branch
      @tag = record.tag
      change = BranchChangelog.new(checkout:, path:, record:, log:)
      @tries = CommitTries.new(BranchCommit.new(checkout:, change:, message: CutterCommit.record(@tag)))
    end

    def problem
      case (result = @tries.result)
      when String then result
      when PushAnswer::RACED then RecordAgain.to("#{@branch} moved under every try to record #{@tag}")
      end
    end
  end
end
