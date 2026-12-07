# frozen_string_literal: true

require_relative "commit_texts"
require_relative "found_manifests"
require_relative "found_tree"
require_relative "version_file"

module Cutter
  class Discovery
    def initialize(github, commit, folder)
      @github = github
      @commit = commit
      @folder = folder
      @texts = CommitTexts.new(github, commit)
    end

    def stating(version)
      paths = version && @github.tree(@commit)
      paths ? found(FoundTree.new(paths, @folder), version.to_s) : []
    end

    private

    def found(tree, version)
      kept = FoundManifests.in(tree).select { |manifest| states?(manifest.files, version) }
      [*kept.flat_map { @texts.stated(it.files) }, *matching(locks(kept, tree), version)]
    end

    def locks(manifests, tree) = VersionFile.list(manifests.filter_map { it.lock(@texts[it.path].to_s, tree) }.uniq)

    def states?(files, version) = @texts.stated(files).all? { it.version == version }

    def matching(files, version) = @texts.stated(files).select { it.version == version }
  end
end
