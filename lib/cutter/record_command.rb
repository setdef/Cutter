# frozen_string_literal: true

module Cutter
  class RecordCommand
    def initialize(command, variables)
      @command = command
      @variables = variables
    end

    def problem(folder) = @command.problem(folder, @variables)
  end
end
