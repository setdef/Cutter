# frozen_string_literal: true

require_relative "hold"

module Cutter
  class BuiltVersion
    UNREADABLE = "the version workflow's record in this run is no JSON object, so Cutter releases nothing"

    def initialize(record, facts)
      @record = record
      @facts = facts
    end

    def problem(tag)
      return Hold.notice(missing(tag)) unless @record.exist?

      found = @record.read
      found ? pinned(found) || inputs(found) || unnamed(found, tag) : Hold.warning(UNREADABLE)
    end

    private

    def short = @facts.fetch(:commit)[0, 7].to_s

    def pin = @facts.fetch(:cutter)

    def missing(tag)
      "#{short} would release as #{tag}, but this run has no record from Cutter's version workflow, so its build " \
        "may carry another version, and Cutter releases nothing: add a job that calls " \
        "setdef/Cutter/.github/workflows/version.yml, build with its version output, and put the job in the needs " \
        "of your build jobs and your release job"
    end

    def pinned(found)
      ran = found["cutter"].to_s
      return if ran == pin

      Hold.warning("the version workflow ran Cutter at #{ran[0, 7]}, and the release workflow at #{pin[0, 7]}, so " \
                   "Cutter releases nothing: pin both at one commit")
    end

    def inputs(found)
      # A version job that couldn't read the settings recorded none, and named
      # no version, which #unnamed says.
      input = found.slice("changelog", "packages").find { |key, value| value != @facts.fetch(key.to_sym) }&.first
      return unless input

      Hold.warning("the version workflow's #{input} input differs from the release workflow's, so Cutter releases " \
                   "nothing: give both the same #{input} input")
    end

    def unnamed(found, tag)
      return if Array(found["tags"]).include?(tag.to_s)

      Hold.warning("the version workflow named no #{tag} for this run's build, so its files may carry another " \
                   "version, and Cutter releases nothing: a later commit's run releases #{short}'s changes")
    end
  end
end
