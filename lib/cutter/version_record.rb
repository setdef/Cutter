# frozen_string_literal: true

require "fileutils"
require "json"
require_relative "hold"

module Cutter
  class VersionRecord
    def self.from(env)
      new(env.fetch("CUTTER_VERSION_RECORD"), cutter: env.fetch("CUTTER_WORKFLOW_SHA"),
                                              changelog: env.fetch("CUTTER_CHANGELOG"),
                                              packages: env.fetch("CUTTER_PACKAGES"), commit: env.fetch("GITHUB_SHA"))
    end

    def initialize(path, **facts)
      @path = path
      @facts = facts
    end

    def problem(tag, short)
      return Hold.notice(missing(tag, short)) unless File.file?(@path)

      found = JSON.parse(File.read(@path))
      differing(found) || unnamed(found, tag, short)
    rescue JSON::ParserError
      Hold.warning("the version workflow's record in this run is no JSON, so Cutter releases nothing")
    end

    def write(tags)
      FileUtils.mkdir_p(File.dirname(@path))
      File.write(@path, JSON.generate({ **@facts, tags: tags.map(&:to_s) }))
    end

    private

    def missing(tag, short)
      "#{short} would release as #{tag}, but this run has no record from Cutter's version workflow, so its build " \
        "may carry another version, and Cutter releases nothing: add a job that calls " \
        "setdef/Cutter/.github/workflows/version.yml, build with its version output, and put the job in the needs " \
        "of your build jobs and your release job"
    end

    def differing(found)
      ran = found["cutter"].to_s
      unless ran == @facts.fetch(:cutter)
        return Hold.warning("the version workflow ran Cutter at #{ran[0, 7]}, and the release workflow at " \
                            "#{@facts.fetch(:cutter)[0, 7]}, so Cutter releases nothing: pin both at one commit")
      end

      input = %i[changelog packages].find { found[it.to_s] != @facts.fetch(it) }
      return unless input

      Hold.warning("the version workflow's #{input} input differs from the release workflow's, so Cutter releases " \
                   "nothing: give both the same #{input} input")
    end

    def unnamed(found, tag, short)
      named = Array(found["tags"]).map { String(it) }
      return if named.include?(tag.to_s)

      told = named.empty? ? "no version" : named.join(", ")
      Hold.warning("the version workflow told this run's build #{told}, and #{short} would release as #{tag}, so " \
                   "Cutter releases nothing: a later commit's run releases it")
    end
  end
end
