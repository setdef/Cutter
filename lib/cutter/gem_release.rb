# frozen_string_literal: true

require "English"
require_relative "gem_file"
require_relative "github/error"
require_relative "version"
require_relative "version_spelling"

module Cutter
  class GemRelease
    # A tag Cutter releases: a package's tag prefix, if any, `v`, if any,
    # and three numbers, with a pre-release's part, such as `-beta.1`, if
    # any. Nothing else may reach the path of a request to
    # GitHub. The prefix's last part is matched lazily, so that it takes no
    # digit of the version.
    VERSION = /\d+\.\d+\.\d+(?:-beta\.\d+)?/
    TAG = %r{\A(?:[A-Za-z0-9_@-][A-Za-z0-9._@-]*/)*(?:[A-Za-z0-9_@-][A-Za-z0-9._@-]*?)??v?(#{VERSION})\z}

    def self.of(tag, step)
      number = tag[TAG, 1] or raise ArgumentError, "#{tag.inspect} is no tag that Cutter releases"
      new(tag, Version.parse(number), step)
    end

    def initialize(tag, version, step)
      @tag = tag
      @version = version
      @step = step
    end

    def key = "rubygems #{@tag}"

    def to_s = @tag

    def push(files, registry)
      @version > Version::STABLE ? gems(files) { |found| pushed(found, files, registry) } : skip
    rescue GitHub::Error
      [$ERROR_INFO.to_s]
    end

    private

    def skip
      @step.notice("Cutter pushes no gem of #{@tag} to RubyGems.org, since a person pushes a gem's first version, " \
                   "1.0.0, and Cutter pushes each release after it")
      []
    end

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
