# frozen_string_literal: true

require_relative "declared_files"
require_relative "package"
require_relative "tag_prefix"
require_relative "undeclared_files"

module Cutter
  class PackageLine
    def self.read(text)
      prefix, changelog = text.split(/\s+/, 2)
      new(prefix.to_s, changelog)
    end

    def self.entry(entry) = new(entry.fetch("prefix"), entry.fetch("changelog"), DeclaredFiles.of(entry))

    def initialize(prefix, changelog, version_files = UndeclaredFiles.new)
      @prefix = prefix
      @changelog = changelog
      @version_files = version_files
    end

    # @dynamic prefix
    attr_reader :prefix

    def problem(prefixes)
      return "the packages input's line #{@prefix} has no changelog path after its tag prefix" unless @changelog
      return "the packages input gives the tag prefix #{@prefix} twice" if prefixes.count(@prefix) > 1

      TagPrefix.new(@prefix).problem&.then { "the packages input's tag prefix #{@prefix} #{it}" }
    end

    def package = Package.new(@prefix, @changelog.to_s, @version_files)
  end
end
