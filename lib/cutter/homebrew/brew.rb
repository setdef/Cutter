# frozen_string_literal: true

require "open3"
require "tmpdir"
require_relative "../runner_log"

module Cutter
  module Homebrew
    class Brew
      # Homebrew loads a formula by running its Ruby, so it gets none of the
      # job's variables, among which are tokens.
      VARIABLES = { "PATH" => "/usr/bin:/bin", "LC_ALL" => "C.UTF-8", "HOMEBREW_NO_ANALYTICS" => "1",
                    "HOMEBREW_NO_AUTO_UPDATE" => "1", "HOMEBREW_NO_ENV_HINTS" => "1",
                    "HOMEBREW_NO_COLOR" => "1" }.freeze

      def self.with(program, log) = Dir.mktmpdir { yield new(program, it, log) }

      def initialize(program, home, log)
        @program = [*program]
        @home = home
        @log = log
      end

      def run(*words)
        @log.puts "Cutter: brew #{words.join(' ')}"
        out, status = Open3.capture2e(VARIABLES.merge("HOME" => @home), *@program, *words, unsetenv_others: true)
        RunnerLog.new(@log).puts(out)
        [out, status.success? || false]
      end
    end
  end
end
