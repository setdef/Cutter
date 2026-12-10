# frozen_string_literal: true

require_relative "version"

module Cutter
  class TagForm
    def version(name, prefix) = pattern(prefix).match(name)&.[](:version)&.then { Version.parse(it) }

    def lead(prefix) = "#{prefix}v"

    private

    def pattern(prefix)
      # Anchored with \A and \z, not with ^ and $, so that no line of a
      # longer name can match.
      /\A#{Regexp.escape(lead(prefix))}(?<version>#{Version::CORE})\z/
    end
  end
end
