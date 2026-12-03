# frozen_string_literal: true

require_relative "step"

module Cutter
  class LoggedStep < Step
    # Text that the runner could read as a workflow command: a line that
    # starts, after any whitespace, with `::`, or holds the older `##[`
    # anywhere. The runner ends a line at `\n` and at `\r`.
    COMMANDABLE = /(?:\A|[\n\r])[[:space:]]*::|##\[/

    def initialize(env, out)
      super
      @log = out
    end

    def summarize(text)
      super
      return @log.puts(text) unless text.match?(COMMANDABLE)

      # A summary line may hold names from the caller's repository, and the
      # runner acts on any line of the log that starts a workflow command, so
      # the runner reads nothing as a command until the line is through, with
      # a token that nothing in the line can know.
      token = Random.urandom(16).unpack1("H*")
      @log.puts("::stop-commands::#{token}", text, "::#{token}::")
    end
  end
end
