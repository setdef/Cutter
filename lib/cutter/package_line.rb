# frozen_string_literal: true

require_relative "package"

module Cutter
  class PackageLine
    # A tag's name may hold these, and nothing in them changes the path of
    # a request to GitHub that the name goes into.
    PREFIX = %r{\A[\w@-][\w.@-]*(?:/[\w@-][\w.@-]*)*/?\z}

    def initialize(text)
      parts = text.split(/\s+/, 2)
      @prefix = parts.fetch(0)
      @changelog = parts[1]
    end

    # @dynamic prefix
    attr_reader :prefix

    def problem(prefixes)
      return "the packages input's line #{@prefix} has no changelog path after its tag prefix" unless @changelog
      return "the packages input gives the tag prefix #{@prefix} twice" if prefixes.count(@prefix) > 1

      return form_problem unless PREFIX.match?(@prefix)

      untitled_problem if package.name.empty?
    end

    def package = Package.new(@prefix, @changelog.to_s)

    private

    def form_problem
      "the packages input's tag prefix #{@prefix} is not letters, digits, and . _ - @, in parts between slashes " \
        "that don't start with a period"
    end

    def untitled_problem
      "the packages input's tag prefix #{@prefix} has no letter or digit to title its releases with"
    end
  end
end
