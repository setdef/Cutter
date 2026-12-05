# frozen_string_literal: true

require "set"
require_relative "found_locks"
require_relative "found_tree"
require_relative "version_file"

module Cutter
  class Discovery
    # The manifests Cutter looks for, by file name, each with the rule that
    # finds the lockfile that locks it.
    MANIFESTS = { "version.rb" => GemLock.new, "package.json" => LockBeside.new("package-lock.json"),
                  "Cargo.toml" => LockAbove.new("Cargo.lock", "[package]"),
                  "pyproject.toml" => LockAbove.new("uv.lock", "[project]") }.freeze
    GEMSPEC = ".gemspec"
    # The most manifests a run reads, a request each, so that a repository
    # of many, such as one that keeps example projects, costs no more.
    MOST = 100

    def initialize(github, commit, news, folder)
      @github = github
      @commit = commit
      @news = news
      @folder = folder
      @found = nil
    end

    def to_a = @found ||= found

    private

    def found
      version = @news.previous_version&.to_s
      paths = version && @github.tree(@commit)
      paths ? stating(FoundTree.new(paths, @folder), version) : []
    end

    def stating(tree, version)
      manifests = tree.named { MANIFESTS.key?(it) || it.end_with?(GEMSPEC) }
      return [] if manifests.size > MOST

      kept = manifests.filter_map { kept(it, version) }
      locks = kept.flat_map { |path, text| rule(path).locks(path, text, tree) }.uniq
      [*kept.flat_map { |path, _text| files(path) }, *VersionFile.list(locks).select { states?(it, version) }]
    end

    def kept(path, version)
      text = @github.file(path, @commit)
      [path, text] if text && files(path).all? { it.stated(text) == version }
    end

    def states?(file, version) = @github.file(file.path, @commit)&.then { file.stated(it) == version }

    def files(path) = VersionFile.declared("path" => path, "kind" => kind(path))

    def kind(path) = path.end_with?(GEMSPEC) ? "gemspec" : File.basename(path)

    def rule(path) = MANIFESTS.fetch(File.basename(path)) { GemLock.new }
  end
end
