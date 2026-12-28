# frozen_string_literal: true

require "fileutils"
require "json"
require_relative "built_version"
require_relative "cut_version"

module Cutter
  class VersionRecord
    # What the cut workflow's record has beside what the version workflow's
    # does: the commit that the run's build takes, or null for none.
    CUT = "cut"
    # A commit's full SHA.
    SHA = /\A\h{40}\z/

    def self.from(env) = unread(env, **env.settings.recorded)

    def self.unread(env, **settings)
      new(env.fetch("CUTTER_VERSION_RECORD"), cutter: env.fetch("CUTTER_WORKFLOW_SHA"), **settings,
                                              commit: env.fetch("GITHUB_SHA"))
    end

    def initialize(path, **facts)
      @path = path
      @facts = facts
    end

    def built = (cut? ? CutVersion : BuiltVersion).new(self, @facts)

    def cut? = cutting.key?(CUT)

    def uncut? = cut? && !cut

    def cut = cutting[CUT].to_s[SHA]

    def exist? = File.file?(@path)

    def read
      Hash.try_convert(JSON.parse(File.read(@path)))
    rescue JSON::ParserError
      nil
    end

    def write(tags) = keep(tags: tags.map(&:to_s))

    def write_cut(tags, commit) = keep(tags: tags.map(&:to_s), CUT.to_sym => commit)

    private

    def keep(more)
      FileUtils.mkdir_p(File.dirname(@path))
      File.write(@path, JSON.generate({ **@facts, **more }))
    end

    def cutting = (read if exist?) || {}
  end
end
