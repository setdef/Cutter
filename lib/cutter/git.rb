# frozen_string_literal: true

require "open3"

module Cutter
  class GitFailure < StandardError
    def self.of(arguments, stderr) = new("git #{arguments.first} failed", stderr:)

    # @dynamic stderr
    attr_reader :stderr

    def initialize(message = nil, stderr: "")
      super(message)
      @stderr = stderr
    end

    def repeats? = false
  end

  class Unfetched < GitFailure; end

  class FetchDenied < GitFailure
    def repeats? = true
  end

  class OldGit < StandardError; end

  class Git
    # git asks no one for a password, and answers in English, which Cutter
    # reads the push's answer in.
    VARIABLES = { "GIT_TERMINAL_PROMPT" => "0", "LC_ALL" => "C" }.freeze

    def initialize(folder, log, variables: {})
      @folder = folder
      @log = log
      @variables = variables
    end

    def run(arguments, config: [], variables: {})
      out, ok, err = try(arguments, config:, variables:)
      ok ? out : raise(GitFailure.of(arguments, err))
    end

    def try(arguments, config: [], variables: {})
      out, err, status = capture(command(config, arguments), variables)
      [out, status.success?, err]
    end

    def attempt(arguments)
      out, _err, status = capture(command([], arguments), {})
      [out, status]
    end

    def bytes(arguments, input = "")
      out, err, status = capture(command([], arguments), {}, stdin_data: input, binmode: true)
      status.success? ? out : raise(GitFailure.of(arguments, err))
    end

    private

    def command(settings, words) = ["git", "-C", @folder, *settings, *words]

    def capture(line, variables, **)
      out, err, status = Open3.capture3(VARIABLES.merge(@variables, variables), *line, **)
      @log.write(err)
      [out, err, status]
    end
  end
end
