# frozen_string_literal: true

require "open3"

module Cutter
  class CallerCommand
    # How GitHub runs a step's script with `shell: bash`, so that the command
    # stops at its first failing line as the caller's other steps do.
    BASH = %w[bash --noprofile --norc -eo pipefail -c].freeze

    def initialize(command, log, shell: BASH)
      @command = command
      @log = log
      @shell = shell
    end

    def problem(folder, variables)
      return if @command.empty?

      command = [*@shell, @command]
      output, status = Open3.capture2e(variables, *command, chdir: folder)
      @log.write(output)
      "the record-command exited with #{status.exitstatus}" unless status.success?
    end
  end
end
