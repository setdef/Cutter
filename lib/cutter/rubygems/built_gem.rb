# frozen_string_literal: true

require "digest"
require "rubygems"
require "rubygems/package"
require_relative "refusal"

module Cutter
  module RubyGems
    class BuiltGem
      # A name that RubyGems.org takes for a gem. It goes into the path of a
      # request, so nothing else may.
      NAME = /\A[\w.-]+\z/

      def initialize(path)
        @path = path
      end

      def name = File.basename(@path)

      def to_s = name

      def integrity = Digest::SHA256.file(@path).hexdigest

      def project = stated[NAME] || raise(Refusal, "#{self} states a name that no gem can have")

      def fault
        # RubyGems.org goes by what the gem states, not by its file's name.
      end

      private

      def stated
        Gem::Package.new(@path).spec.name.to_s
      rescue Gem::Package::Error, Zlib::Error, ArgumentError
        raise Refusal, "#{self} is no gem that RubyGems can read"
      end
    end
  end
end
