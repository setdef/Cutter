# frozen_string_literal: true

require_relative "caller_command"
require_relative "record_command"
require_relative "recording"
require_relative "release_branch"

module Cutter
  class BranchRecords
    def initialize(record:, path:, log:)
      @record = record
      @path = path
      @log = log
    end

    def on(branch, checkouts, command)
      tagged = recording(checkouts.call(branch), @record, command)
      return [tagged] if branch == ReleaseBranch::TRUNK

      # Trunk's changelog records every release, and trunk's tip runs no
      # record-command: its version files are trunk's own.
      [tagged, recording(checkouts.call(ReleaseBranch::TRUNK), @record.copy, RecordCommand.new(none, {}))]
    end

    private

    def none = CallerCommand.new("", @log)

    def recording(checkout, record, command) = Recording.new(checkout:, path: @path, record:, command:, log: @log)
  end
end
