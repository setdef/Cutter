# frozen_string_literal: true

require_relative "series"
require_relative "tag_form"
require_relative "version"

module Cutter
  class DeclaredVersion
    # A version of Semantic Versioning, which a tag can carry, and nothing
    # else on the line.
    WHOLE = /\A#{TagForm::WITH_PRERELEASE}\z/
    DESCRIBED = "its version-from declaration describes"
    UNSET = "put the version-from setting right"

    def initialize(place, stated)
      @place = place
      @stated = stated
    end

    def version = Version.parse(texts.first.to_s)

    def problem = missing || mismatched || unversioned

    def to_s = @place

    private

    def texts = @stated.to_a.filter_map { it }.uniq

    def missing
      stated = @stated
      return "#{@place} is not a file; #{UNSET}" unless stated

      "#{@place} has no line #{DESCRIBED}; #{UNSET}" if stated.include?(nil)
    end

    def mismatched
      "#{@place} states #{Series.new(texts)} on the lines #{DESCRIBED}" if texts.size > 1
    end

    def unversioned
      found = texts.first
      "#{@place} states #{found}, which is no version such as 4.1.0 or 4.1.0-dev" unless WHOLE.match?(found.to_s)
    end
  end
end
