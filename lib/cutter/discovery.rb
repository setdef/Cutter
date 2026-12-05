# frozen_string_literal: true

require_relative "found_manifests"
require_relative "found_tree"
require_relative "stated_files"
require_relative "version_file"

module Cutter
  class Discovery
    # The most manifests a run reads, a request each, so that a repository
    # of many, such as one that keeps example projects, costs no more.
    MOST = 100

    def initialize(github, commit, news, folder)
      @github = github
      @commit = commit
      @news = news
      @folder = folder
    end

    def found
      version = @news.previous_version
      return [] unless version

      paths = @github.tree(@commit)
      paths ? stating(FoundTree.new(paths, @folder), version.to_s) : []
    end

    private

    def stating(tree, version)
      paths = tree.named { FoundManifests.named?(it) }
      return [] if paths.size > MOST

      kept = paths.filter_map { FoundManifests.at(it).kept(@github, @commit, version) }
      [*kept.flat_map(&:files), *locked(kept.flat_map { it.locks(tree) }.uniq, version)]
    end

    def locked(locks, version) = StatedFiles.new(@github, VersionFile.list(locks), @commit).stating(version)
  end

  class FoundList
    def initialize(discovery)
      @discovery = discovery
      @to_a = nil
    end

    def to_a = @to_a ||= @discovery.found
  end
end
