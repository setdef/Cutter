# frozen_string_literal: true

require_relative "built_gem"

module Cutter
  module RubyGems
    module Channel
      def self.to_s = "RubyGems.org"

      def self.file(path) = BuiltGem.new(path)

      def self.unknown(gem)
        "RubyGems.org doesn't have #{gem} yet. Once GitHub has a release with it, run " \
          "`cutter connect rubygems #{gem}`, which publishes it."
      end
    end
  end
end
