# frozen_string_literal: true

require_relative "found_tree"

module Cutter
  class GemPlace
    LOCKFILE = "Gemfile.lock"
    # Where `bundle gem` puts a gem's version: lib/NAME/version.rb, below
    # the gem's root, each `-` of the name a folder (checked with Bundler
    # 4.0.20, which put `invoice-tools`'s in lib/invoice/tools/version.rb).
    VERSION_RB = %r{\A(?:(.*)/)?lib/(.+)/version\.rb\z}
    # The extension of a gemspec's file name.
    GEMSPEC = ".gemspec"

    def self.of(path)
      return new(FoundTree.parent(path), File.basename(path, GEMSPEC)) if path.end_with?(GEMSPEC)

      VERSION_RB.match(path)&.then { new(it[1].to_s, it[2].to_s.tr("/", "-")) }
    end

    def initialize(root, name)
      @root = root
      @name = name
    end

    # @dynamic root, name
    attr_reader :root, :name

    def lock(tree)
      found = tree.at(@root, LOCKFILE)
      { "path" => found, "kind" => LOCKFILE, "name" => @name } if found
    end
  end
end
