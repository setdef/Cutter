# frozen_string_literal: true

require "open3"
require "tmpdir"
require_relative "../runner_log"
require_relative "validator_output"

module Cutter
  module Scoop
    class Validator
      # The script that loads Scoop's validator.
      SCRIPT = File.join(__dir__.to_s, "check.ps1")
      # pwsh gets none of the job's variables, among which are tokens.
      VARIABLES = { "PATH" => "/usr/bin:/bin", "LC_ALL" => "C.UTF-8", "POWERSHELL_TELEMETRY_OPTOUT" => "1",
                    "POWERSHELL_UPDATECHECK" => "Off" }.freeze
      OPTIONS = %w[-NoProfile -NonInteractive -File].freeze

      def self.with(program, scoop, log) = Dir.mktmpdir { yield new(program, scoop, it, log) }

      def initialize(program, scoop, home, log)
        @command = [*program, *OPTIONS, SCRIPT, scoop]
        @home = home
        @log = log
      end

      def faults(file)
        @log.puts "Cutter: Scoop's check of #{File.basename(file)}"
        out, err, status = Open3.capture3(VARIABLES.merge("HOME" => @home), *@command, file, unsetenv_others: true)
        RunnerLog.new(@log).puts("#{out}#{err}")
        ValidatorOutput.new(out, status.success?).faults
      end
    end
  end
end
