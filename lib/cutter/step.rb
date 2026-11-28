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

    def publish(commit:, version:, tag:)
      output(commit:, version:, tag:, published: true)
      summarize("Published the release #{tag} of #{commit}.")
    end

    def stop(message)
      error(message)
      output(published: false)
      summarize(message)
    end

    def error(message) = @out.puts("::error::#{message.gsub(/[%\r\n]/, ESCAPES)}")

    private

    def append(variable, text) = File.write(@env.fetch(variable), text, mode: "ab")
  end
end
