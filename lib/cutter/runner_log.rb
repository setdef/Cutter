# frozen_string_literal: true

module Cutter
  class RunnerLog
    # Text that the runner could read as a workflow command: a line that
    # starts, after any whitespace, with `::`, or holds the older `##[`
    # anywhere. The runner ends a line at `\n` and at `\r`.
    COMMANDABLE = /(?:\A|[\n\r])[[:space:]]*::|##\[/

    def initialize(out)
      @out = out
    end

    def puts(text)
      return @out.puts(text) unless text.match?(COMMANDABLE)

      # The text may hold names from the caller's repository, and the runner
      # acts on any line of the log that starts a workflow command, so the
      # runner reads nothing as a command until the text is through, with a
      # token that nothing in the text can know. The runner prints both
      # commands and adds a stop token of more than six characters to its
      # secret masker, so this 32-character one shows in the log as asterisks.
      token = Random.urandom(16).unpack1("H*")
      @out.puts("::stop-commands::#{token}", text, "::#{token}::")
    end
  end
end
