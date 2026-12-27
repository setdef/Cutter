# frozen_string_literal: true

require "rubygems"
require "rubygems/package"
require_relative "refusal"

module Cutter
  module RubyGems
    class BuiltGem
      # A name that RubyGems.org takes for a gem. It goes into the path of a
      # request, so nothing else may.
      NAME = /\A[\w.-]+\z/

      NONE = "no artifact of this run with the name you gave holds a file whose name ends in .gem"

      def self.all(folder)
        found = folder.paths.grep(/\.gem\z/)
        raise Refusal, NONE if found.empty?

        found.map { new(folder.path_of(it)) }
      end

      def initialize(path)
        @path = path
      end

      def name = @name ||= stated[NAME] || raise(Refusal, "#{file} states a name that no gem can have")

      def line(held)
        return "RubyGems.org has #{file} already." if held.include?(file)

        "Cutter would publish #{file} to RubyGems.org."
      end

      private

      def file = File.basename(@path)

      def stated
        Gem::Package.new(@path).spec.name.to_s
      rescue Gem::Package::Error, Zlib::Error, ArgumentError
        raise Refusal, "#{file} is no gem that RubyGems can read"
      end
    end
  end
end
