# frozen_string_literal: true

require_relative "push_answer"
require_relative "record_again"
require_relative "record_attempt"
require_relative "trunk_changelog"

module Cutter
  class Recording
    TRIES = 3

    def initialize(checkout:, path:, record:, command:, log:)
      @attempt = RecordAttempt.new(checkout:, command:, record:,
                                   changelog: TrunkChangelog.new(checkout:, path:, record:, log:))
      @tag = record.tag
      @result = nil
    end

    def problem
      result = tries.find { it != PushAnswer::RACED } || PushAnswer::RACED
      @result = result
      case result
      when String then result
      when PushAnswer::RACED then RecordAgain.to("trunk moved under every try to record #{@tag}")
      end
    end

    def pushed? = @result == RecordAttempt::PUSHED

    private

    def tries = TRIES.times.lazy.map { @attempt.result }
  end
end
