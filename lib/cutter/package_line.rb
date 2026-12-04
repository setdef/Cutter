# frozen_string_literal: true

require_relative "package"
require_relative "tag_prefix"

module Cutter
  class PackageLine
    def self.read(text)
      prefix, changelog = text.split(/\s+/, 2)
      new(prefix.to_s, changelog)
    end

    def initialize(prefix, changelog)
      @prefix = prefix
      @changelog = changelog
    end

    # @dynamic prefix
    attr_reader :prefix

    def problem(prefixes)
      return "the packages input's line #{@prefix} has no changelog path after its tag prefix" unless @changelog
      return "the packages input gives the tag prefix #{@prefix} twice" if prefixes.count(@prefix) > 1

      TagPrefix.new(@prefix).problem&.then { "the packages input's tag prefix #{@prefix} #{it}" }
    end

    def package = Package.new(@prefix, @changelog.to_s)
  end
end
