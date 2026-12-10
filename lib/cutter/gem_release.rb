# frozen_string_literal: true

require "English"
require_relative "gem_file"
require_relative "github/error"
require_relative "version"

module Cutter
  class GemRelease
    # A tag Cutter releases: a package's tag prefix, if any, `v`, if any,
    # and three numbers. Nothing else may reach the path of a request to
    # GitHub. The prefix's last part is matched lazily, so that it takes no
    # digit of the version.
    TAG = %r{\A(?:[A-Za-z0-9_@-][A-Za-z0-9._@-]*/)*(?:[A-Za-z0-9_@-][A-Za-z0-9._@-]*?)??v?(\d+\.\d+\.\d+)\z}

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

    def pushed(gems, files, registry) = gems.filter_map { GemFile.new(it, @version, @step).push(files, registry) }

    def gems(files)
      found = files.of(@tag)
      return ["GitHub has no published release of #{@tag}"] unless found

      gems = found.select(&:gem?)
      gems.empty? ? ["the release #{@tag} has no file whose name ends in .gem"] : yield(gems)
    end
  end
end
