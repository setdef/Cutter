# frozen_string_literal: true

require "open3"

module Cutter
  class GitFailure < StandardError; end

  class OldGit < StandardError; end

  class Git
    # git asks no one for a password, and answers in English, which Cutter
    # reads the push's answer in.
    VARIABLES = { "GIT_TERMINAL_PROMPT" => "0", "LC_ALL" => "C" }.freeze

    def initialize(folder, log)
      @folder = folder
      @log = log
    end

    def run(arguments, config: [], variables: {})
      out, ok = try(arguments, config:, variables:)
      ok ? out : raise(GitFailure, "git #{arguments.first} failed")
    end

    def try(arguments, config: [], variables: {})
      out, status = capture(command(config, arguments), variables)
      [out, status.success?]
    end

    def attempt(arguments) = capture(command([], arguments), {})

    private

    def command(settings, words) = ["git", "-C", @folder, *settings, *words]

    def capture(line, variables)
      out, err, status = Open3.capture3(VARIABLES.merge(variables), *line)
      @log.write(err)
      [out, status]
    end
  end
end
