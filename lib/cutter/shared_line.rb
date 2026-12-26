# frozen_string_literal: true

require_relative "named_line"
require_relative "stated_file"
require_relative "version_file"

module Cutter
  class SharedLine
    def initialize(declaration, name, shared)
      @files = SharedLine.files(declaration, name)
      @shared = shared
    end

    def self.files(declaration, name)
      return VersionFile.declared(name.fill(declaration)) if declaration.key?("kind")

      [VersionFile.new(name.in(declaration.fetch("path")), NamedLine.new(declaration, name))]
    end

    def name = @shared.name

    def paths(_texts) = []

    def stated(_texts, _kept, _claims) = []

    def lines(texts)
      found = found(texts)
      found.empty? ? @shared.lacking(texts) : found
    end

    def any?(texts) = found(texts).any?

    private

    def found(texts) = texts.stated(@files).select(&:version).map { it.of(name) }
  end
end
