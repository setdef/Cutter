# frozen_string_literal: true

require_relative "branch_work"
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
      checkout = checkouts.call(branch)
      tagged = recording(checkout, @record, BranchWork.new(@project, checkout, run(command)))
      return [tagged] if branch == @trunk

      # Trunk's changelog records every release, and its version files are
      # trunk's own: a patch's version goes into none, and no record-command
      # runs there.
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
