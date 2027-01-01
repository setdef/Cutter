# frozen_string_literal: true

require "English"
require_relative "github/error"
require_relative "release_tag"
require_relative "released_gem"
require_relative "unlisted_files"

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

    def push(files, catalog, registry)
      gems(files) do |found|
        unlisted = UnlistedFiles.new(catalog, @step)
        ReleasedGem.of(@version, found).flat_map { unlisted.of(it).push(files, registry, @step) }
      end
    rescue GitHub::Error
      [$ERROR_INFO.to_s]
    end

    private

    def gems(files)
      found = files.of(@tag)
      return ["GitHub has no published release of #{@tag}"] unless found

      gems = found.select(&:gem?)
      gems.empty? ? ["the release #{@tag} has no file whose name ends in .gem"] : yield(gems)
    end
  end
end
