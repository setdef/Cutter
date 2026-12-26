# frozen_string_literal: true

require_relative "found_tree"
require_relative "path_gems"

module Cutter
  class GemPlace
    LOCKFILE = "Gemfile.lock"
    # Where `bundle gem` puts a gem's version: lib/NAME/version.rb, below
    # the gem's root, each `-` of the name a folder (checked with Bundler
    # 4.0.20, which put `invoice-tools`'s in lib/invoice/tools/version.rb).
    VERSION_RB = %r{\A(?:(.*)/)?lib/(.+)/version\.rb\z}
    # The extension of a gemspec's file name.
    GEMSPEC = ".gemspec"
    # The most lockfiles Cutter reads to find those that lock a gem, a
    # request each. With more, it takes the one at the gem's root alone.
    MOST = 100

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

    def locks(texts, tree)
      [tree.at(@root, LOCKFILE), *locking(texts, tree.named(LOCKFILE))].compact.uniq.map do |path|
        { "path" => path, "kind" => LOCKFILE, "name" => @name }
      end
    end

    private

    def locking(texts, lockfiles)
      # A lockfile anywhere in the repository may lock the gem by its folder,
      # as one at the root does for the gems of a monorepo, or one of another
      # gem that requires this one.
      return [] if lockfiles.size > MOST

      lockfiles.select { PathGems.new(it, texts[it].to_s).section(self) }
    end
  end
end
