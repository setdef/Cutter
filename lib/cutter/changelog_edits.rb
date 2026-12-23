# frozen_string_literal: true

module Cutter
  class ChangelogEdits
    include Enumerable

    # Each commit costs a request or more, so the walk stops short of
    # spending a run's requests on a release nobody recorded for long.
    LIMIT = 100
    # Matches the path of a README, a changelog, or a page in a folder named
    # doc or docs. Other Markdown may be what a project ships, as the pages
    # of a website are.
    DOCUMENTATION = %r{(?:\A|/)(?:README|CHANGELOG|docs?/.+)\.(?:md|markdown)\z}i

    def initialize(github, path, base, tip)
      @github = github
      @path = path
      @base = base
      @tip = tip
    end

    def each(&) = commits.select { rewords?(it.sha) }.each(&)

    private

    def commits = mainline.then { it.size > LIMIT ? [] : it.reverse }

    def mainline = first_parents(@github.commits(@base, @tip).to_h { [it.sha, it] })

    def first_parents(after)
      # A merge is one change to the branch, so the code a merge brings
      # counts beside the entry it brings, whatever commit has each.
      Enumerator.produce(@tip) { after.fetch(it).parent }.take_while { after.key?(it) }.filter_map { after[it] }
    end

    def rewords?(commit)
      files = @github.changed_files(commit)
      paths = files.paths
      paths.include?(@path) && !files.at_limit? && (paths - [@path]).all?(DOCUMENTATION)
    end
  end
end
