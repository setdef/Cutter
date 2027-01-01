# frozen_string_literal: true

require_relative "../prose"

module Cutter
  module CommandLine
    class RubyGemsTask
      def self.of(gem, catalog, setup)
        held = catalog.files(gem.name)
        new(gem.without(held.to_a), held ? "publish" : "create it with", setup)
      end

      def initialize(gem, verb, setup)
        @gem = gem
        @verb = verb
        @setup = setup
      end

      def package = @gem.name

      def assets = @gem.assets

      def todo
        files = @gem.files
        trust = "have RubyGems.org trust Cutter's rubygems.yml in this repository"
        files.empty? ? "#{trust}, unless it does" : "#{@verb} #{Prose.list(files)}, and #{trust}"
      end

      def run = @setup.make(@gem)

      def done = "RubyGems.org has #{@gem.version}, and trusts Cutter's rubygems.yml in this repository"
    end
  end
end
