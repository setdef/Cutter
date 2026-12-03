# frozen_string_literal: true

require "fileutils"
require "json"
require_relative "built_version"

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

    def built = BuiltVersion.new(self, @facts)

    def exist? = File.file?(@path)

    def read
      Hash.try_convert(JSON.parse(File.read(@path)))
    rescue JSON::ParserError
      nil
    end

    def write(tags)
      FileUtils.mkdir_p(File.dirname(@path))
      File.write(@path, JSON.generate({ **@facts, tags: tags.map(&:to_s) }))
    end
  end
end
