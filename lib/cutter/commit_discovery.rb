# frozen_string_literal: true

require_relative "commit_texts"
require_relative "found_manifests"
require_relative "found_tree"
require_relative "version_file"

module Cutter
  class CommitDiscovery
    def initialize(github, commit, folder)
      @folder = folder
      @texts = CommitTexts.new(github, commit)
    end

    def stating(versions)
      paths = @texts.paths
      paths ? found(FoundTree.new(paths, @folder), versions) : []
    end

    def moved(versions, release)
      # A fixture that states some version of its own states it in the
      # release's tree too.
      stating(versions).reject { reading(it).to_s == release.reading(it).to_s }
    end

    def reading(file)
      path = file.path
      file.reading(@texts[path].to_s) if @texts.paths.to_a.include?(path)
    end

    def stated(files) = @texts.stated(files)

    private

    def found(tree, versions)
      kept = FoundManifests.in(tree).select { |manifest| states?(manifest.files, versions) }
      [*kept.flat_map(&:files), *locks(kept, tree).select { states?([it], versions) }]
    end

    def locks(manifests, tree) = VersionFile.list(manifests.flat_map { it.locks(@texts, tree) }.uniq)

    def states?(files, versions) = @texts.stated(files).all? { versions.include?(it.reading) }
  end
end
