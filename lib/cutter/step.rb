# frozen_string_literal: true

module Cutter
  class Step
    # GitHub reads a workflow command's message up to the end of its line, and
    # decodes these escapes in it.
    ESCAPES = { "%" => "%25", "\r" => "%0D", "\n" => "%0A" }.freeze
    # The outputs of a run that releases nothing, and names no release.
    UNRELEASED = { commit: "", version: "", tag: "", published: false, record: false }.freeze

    def initialize(env, out)
      @env = env
      @out = out
    end

    def output(values) = append("GITHUB_OUTPUT", values.map { |name, value| "#{name}=#{value}\n" }.join)

    def summarize(text) = append("GITHUB_STEP_SUMMARY", "#{text}\n")

    def publish(commit:, version:, tag:)
      output(commit:, version:, tag:, published: true, record: true)
      summarize("Published the release #{tag} of #{commit}.")
    end

    def unrecorded(commit:, version:, tag:)
      output(commit:, version:, tag:, published: false, record: true)
      summarize("GitHub has published #{tag} of #{commit}, and trunk's changelog has no ## [#{version}] heading yet, " \
                "so Cutter records the release.")
    end

    def stop(message)
      error(message)
      output(published: false, record: false)
      summarize(message)
    end

    def preview(summary, problem: nil, **found)
      output({ **UNRELEASED, **found })
      note(summary, problem)
    end

    def note(summary, problem = nil)
      warning(problem) if problem
      summarize(summary)
    end

    def mask(value)
      command("add-mask", value)
      # A pipe buffers standard output, and the runner hides only what it has
      # read, so the next request or git call that uses the value must not
      # get ahead of the command.
      @out.flush
    end

    def error(message) = annotate("error", message)

    def warning(message) = annotate("warning", message)

    private

    def annotate(level, message) = command(level, message)

    def command(name, message) = @out.puts("::#{name}::#{message.gsub(/[%\r\n]/, ESCAPES)}")

    def append(variable, text) = File.write(@env.fetch(variable), text, mode: "ab")
  end
end
