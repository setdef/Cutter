# frozen_string_literal: true

require_relative "cut_paths"
require_relative "cutter_commit"
require_relative "earlier_cut"
require_relative "version_allowance"

module Cutter
  class NewCut
    def initialize(github, base, packages)
      @github = github
      @base = base
      @packages = packages
      @paths = CutPaths.new(github, base)
    end

    # @dynamic paths
    attr_reader :paths

    def of(free, all = free)
      # An earlier try of the run may have released a package from its cut.
      earlier = EarlierCut.new(@github, @base, all)
      earlier.commit(free) || written(earlier.with(free).select(&:behind?).map(&:tag))
    end

    private

    def written(tags)
      return @base if tags.empty?

      # The files the release job looks for in the commit, by its own rule.
      lines = VersionAllowance.new(@github, @base, @packages, tags.map(&:to_s)).lines
      # @type var files: Hash[String, [String, String]]
      files = lines.paths.to_h { [it, [@paths.mode(it), lines.contents(it).to_s]] }
      @github.create_commit(@base, CutterCommit.version(tags).to_s, files)
    end
  end
end
