# frozen_string_literal: true

module Cutter
  class ChangelogEdit
    # Matches the path of a README, a changelog, or a page in a folder named
    # doc or docs. Other Markdown may be what a project ships, as the pages
    # of a website are.
    DOCUMENTATION = %r{(?:\A|/)(?:README|CHANGELOG|docs?/.+)\.(?:md|markdown)\z}i

    def initialize(commit, files, path)
      @commit = commit
      @files = files
      @path = path
    end

    def sha = @commit.sha

    def parent = @commit.parent

    def ends = [parent, sha]

    def touches?
      # A list that GitHub may have cut short can lack the changelog.
      unlisted? || paths.include?(@path)
    end

    def documentation? = !unlisted? && (paths - [@path]).all?(DOCUMENTATION)

    private

    def unlisted? = @files.at_limit?

    def paths = @files.paths
  end
end
