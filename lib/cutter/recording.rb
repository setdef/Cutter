# frozen_string_literal: true

require_relative "branch_changelog"
require_relative "branch_writing"
require_relative "cutter_commit"
require_relative "push_answer"
require_relative "record_again"
require_relative "record_change"

module Cutter
  class Recording < BranchWriting
    def initialize(checkout:, path:, record:, command:, log:)
      @changelog = BranchChangelog.new(checkout:, path:, record:, log:)
      tag = record.tag
      super(checkout, tag, RecordChange.new(changelog: @changelog, command:, folder: checkout.folder),
            CutterCommit.record(tag))
    end

    def problem
      case (result = tries.result)
      when String then result
      when PushAnswer::RACED then RecordAgain.to("#{branch} moved under every try to record #{tag}")
      end
    end

    def later?
      # A push that failed may not fail again, so a later run records it.
      tries.last == PushAnswer::FAILED
    end

    def doubt = @changelog.doubt

    def unchanged
      "The changelog on #{branch} already records #{tag}, so Cutter made no commit and started no workflow there."
    end

    def made = "Recorded #{tag} on #{branch} in #{commit}"

    def stands = "#{tag} is recorded on #{branch} in #{short}"
  end
end
