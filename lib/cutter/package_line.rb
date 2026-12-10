# frozen_string_literal: true

require_relative "declared_files"
require_relative "package"
require_relative "tag_form"
require_relative "tag_prefix"
require_relative "undeclared_files"

module Cutter
  class PackageLine
    def self.read(text, form = TagForm.new)
      prefix, changelog = text.split(/\s+/, 2)
      new(prefix.to_s, changelog, UndeclaredFiles.new, form)
    end

    def self.entry(entry, form) = new(entry.fetch("prefix"), entry.fetch("changelog"), DeclaredFiles.of(entry), form)

    def initialize(prefix, changelog, version_files = UndeclaredFiles.new, form = TagForm.new)
      @prefix = prefix
      @changelog = changelog
      @version_files = version_files
      @form = form
    end

    # @dynamic prefix
    attr_reader :prefix

    def problem(prefixes)
      return "the packages input's line #{@prefix} has no changelog path after its tag prefix" unless @changelog
      return "the packages input gives the tag prefix #{@prefix} twice" if prefixes.count(@prefix) > 1

      TagPrefix.new(@prefix).problem&.then { "the packages input's tag prefix #{@prefix} #{it}" }
    end

    def package = Package.new(@prefix, @changelog.to_s, @version_files, @form)
  end
end
