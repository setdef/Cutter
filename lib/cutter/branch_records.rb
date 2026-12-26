# frozen_string_literal: true

require_relative "caller_command"
require_relative "record_command"
require_relative "recording"

module Cutter
  class BranchRecords
    def initialize(record:, project:, trunk:, log:)
      @trunk = trunk
      @record = record
      @project = project
      @log = log
    end

    def on(branch, checkouts, command)
      tagged = recording(checkouts.call(branch), @record, run(command))
      return [tagged] if branch == @trunk

      # Trunk's changelog records every release, and trunk's tip runs no
      # record-command: its version files are trunk's own.
      [tagged, recording(checkouts.call(@trunk), @record.copy, RecordCommand.new(none, {}))]
    end

    private

    def none = CallerCommand.new("", @log)

    def run(command) = @record.command(command).with(@project.variables)

    def recording(checkout, record, command)
      Recording.new(checkout:, path: @project.changelog, record:, command:, log: @log)
    end
  end
end
