# frozen_string_literal: true

require_relative "hold"
require_relative "record_match"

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
      return Hold.warning(UNREADABLE) unless found

      match(found).problem || unnamed(found, tag)
    end

    private

    # @dynamic facts
    attr_reader :facts

    def short = @facts.fetch(:commit)[0, 7].to_s

    def missing(tag)
      "#{short} would release as #{tag}, but this run has no record of what its build was given, so its files may " \
        "carry another version, and Cutter releases nothing: add a job that calls " \
        "setdef/Cutter/.github/workflows/cut.yml, have your build jobs check out its commit output, and put the job " \
        "in the needs of your build jobs and your release job"
    end

    def unnamed(found, tag) = (Hold.warning(lacking(tag)) unless Array(found["tags"]).include?(tag.to_s))

    def match(found) = RecordMatch.new(found, @facts, "the version workflow")

    def lacking(tag)
      "the version workflow named no #{tag} for this run's build, so its files may carry another version, and Cutter " \
        "releases nothing: a later commit's run releases #{short}'s changes"
    end
  end
end
