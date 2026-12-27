# frozen_string_literal: true

module Cutter
  class BranchWork
    def initialize(project, checkout, command)
      @project = project
      @checkout = checkout
      @command = command
    end

    def problem(folder)
      @project.bring_version(@checkout)
      @command.problem(folder)
    end
  end
end
