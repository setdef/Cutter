# frozen_string_literal: true

module Cutter
  class RecordCommand
    def self.of(command, version, previous)
      new(command, { "CUTTER_VERSION" => version.to_s, "CUTTER_PREVIOUS_VERSION" => previous.to_s })
    end

    def initialize(command, variables)
      @command = command
      @variables = variables
    end

    def problem(folder) = @command.problem(folder, @variables)

    def with(variables) = RecordCommand.new(@command, @variables.merge(variables))
  end
end
