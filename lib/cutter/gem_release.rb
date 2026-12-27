# frozen_string_literal: true

require "English"
require_relative "github/error"
require_relative "release_tag"
require_relative "released_gem"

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
      ReleasedGem.of(@version, gems).flat_map { it.push(files, registry, @step) }
    end

    def gems(files)
      found = files.of(@tag)
      return ["GitHub has no published release of #{@tag}"] unless found

      gems = found.select(&:gem?)
      gems.empty? ? ["the release #{@tag} has no file whose name ends in .gem"] : yield(gems)
    end
  end
end
