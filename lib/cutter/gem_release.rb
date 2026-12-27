# frozen_string_literal: true

require "English"
require_relative "gem_file"
require_relative "github/error"
require_relative "release_tag"
require_relative "version_spelling"

module Cutter
  class GemRelease
    def self.of(tag, step) = new(tag, ReleaseTag.version(tag), step)

    def initialize(tag, version, step)
      @tag = tag
      @version = version
      @step = step
    end

    def key = "rubygems #{@tag}"

    def to_s = @tag

    def push(files, registry)
      gems(files) { |found| pushed(found, files, registry) }
    rescue GitHub::Error
      [$ERROR_INFO.to_s]
    end

    private

    def pushed(gems, files, registry)
      # RubyGems names a gem of a pre-release for its own spelling of the
      # version, such as 2.0.0.pre.beta.1.
      spelled = VersionSpelling::RUBYGEMS.spelled(@version)
      gems.filter_map { GemFile.new(it, spelled, @step).push(files, registry) }
    end

    def gems(files)
      found = files.of(@tag)
      return ["GitHub has no published release of #{@tag}"] unless found

      gems = found.select(&:gem?)
      gems.empty? ? ["the release #{@tag} has no file whose name ends in .gem"] : yield(gems)
    end
  end
end
