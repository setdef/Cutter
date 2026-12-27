# frozen_string_literal: true

require_relative "hold"

module Cutter
  class RecordMatch
    def initialize(found, facts, workflow)
      @found = found
      @facts = facts
      @workflow = workflow
    end

    def problem = pinned || inputs

    private

    def pinned
      pin = @facts.fetch(:cutter)
      ran = @found["cutter"].to_s
      return if ran == pin

      Hold.warning("#{@workflow} ran Cutter at #{ran[0, 7]}, and the release workflow at #{pin[0, 7]}, so " \
                   "Cutter releases nothing: pin both at one commit")
    end

    def inputs
      # A job that couldn't read the settings recorded none, and named no
      # version, which BuiltVersion says.
      input = @found.slice("changelog", "packages").find { |key, value| value != @facts.fetch(key.to_sym) }&.first
      Hold.warning(differing(input)) if input
    end

    def differing(input)
      "#{@workflow}'s #{input} input differs from the release workflow's, so Cutter releases nothing: give both the " \
        "same #{input} input"
    end
  end
end
