# frozen_string_literal: true

module Cutter
  class RecordChange
    def initialize(changelog:, command:, folder:)
      @changelog = changelog
      @command = command
      @folder = folder
    end

    def write = @changelog.write || @command.problem(@folder)

    def source = "the record-command"
  end
end
