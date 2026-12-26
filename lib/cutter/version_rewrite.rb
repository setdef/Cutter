# frozen_string_literal: true

require_relative "rewritten_text"
require_relative "version_spelling"

module Cutter
  class VersionRewrite
    SPELLINGS = [VersionSpelling::SEMVER, VersionSpelling::RUBYGEMS, VersionSpelling::PEP440].freeze

    def initialize(past, commit)
      @past = past
      @sha = commit.sha
      @parent = commit.parent
      @versions = commit.versions
    end

    def exact? = paths.any? && paths.all? { text(it).only?(written) }

    private

    def paths
      # A commit that says it wrote no version is none of Cutter's.
      @paths ||= @versions.any? ? @past.rewritten(@parent, @sha).to_a : []
    end

    def written = SPELLINGS.flat_map { |spelling| @versions.map { spelling.spelled(it) } }

    def text(path) = RewrittenText.new(@past.text(path, @parent).to_s, @past.text(path, @sha).to_s)
  end
end
