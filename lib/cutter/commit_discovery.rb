# frozen_string_literal: true

require_relative "commit_texts"
require_relative "found_manifests"
require_relative "found_tree"
require_relative "version"
require_relative "version_file"

module Cutter
  class CommitDiscovery
    def initialize(github, commit, folder)
      @github = github
      @commit = commit
      @folder = folder
      @texts = CommitTexts.new(github, commit)
    end

    def stating(version)
      paths = @github.tree(@commit)
      paths ? found(FoundTree.new(paths, @folder), version) : []
    end

    def stated(files) = @texts.stated(files)

    private

    def found(tree, version)
      kept = FoundManifests.in(tree).select { |manifest| states?(manifest.files, version) }
      [*kept.flat_map(&:files), *locks(kept, tree).select { states?([it], version) }]
    end

    def locks(manifests, tree) = VersionFile.list(manifests.filter_map { it.lock(@texts[it.path].to_s, tree) }.uniq)

    def states?(files, version) = @texts.stated(files).all? { it.states?(Version.parse(version)) }
  end
end
