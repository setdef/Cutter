# frozen_string_literal: true

module Cutter
  class Step
    # GitHub reads a workflow command's message up to the end of its line, and
    # decodes these escapes in it.
    ESCAPES = { "%" => "%25", "\r" => "%0D", "\n" => "%0A" }.freeze

    def initialize(env, out)
      @env = env
      @out = out
    end

    def output(values) = append("GITHUB_OUTPUT", values.map { |name, value| "#{name}=#{value}\n" }.join)

    def summarize(text) = append("GITHUB_STEP_SUMMARY", "#{text}\n")

    def note(summary, problem = nil)
      warning(problem) if problem
      summarize(summary)
    end

    def notice(message)
      command("notice", message)
      summarize(message)
    end

    def mask(value)
      command("add-mask", value)
      # A pipe buffers standard output, and the runner hides only what it has
      # read, so the next request or git call that uses the value must not
      # get ahead of the command.
      @out.flush
    end

    def error(message) = command("error", message)

    def warning(message) = command("warning", message)

    private

    def command(name, message) = @out.puts("::#{name}::#{message.gsub(/[%\r\n]/, ESCAPES)}")

    def append(variable, text) = File.write(@env.fetch(variable), text, mode: "ab")
  end
end
