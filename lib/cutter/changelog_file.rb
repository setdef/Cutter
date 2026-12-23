# frozen_string_literal: true

require_relative "changelog"
require_relative "changelog_commits"
require_relative "changelog_edits"
require_relative "entries_since"
require_relative "entry_trail"
require_relative "no_changelog"

module Cutter
  class ChangelogFile
    def initialize(github, path, commit)
      @github = github
      @path = path
      @commit = commit
      @others = {}
    end

    def at(commit) = @others[commit] ||= ChangelogFile.new(@github, @path, commit)

    def problem
      found = changelog.problem
      "#{self} #{found}" if found
    end

    def changes = changelog.changes

    def versions = changelog.versions

    def dated(version) = changelog.dated(version)

    def count(text) = [changes, *versions.map { dated(it) }].sum { |entries| entries.count { it.text == text } }

    def edits_since(base) = ChangelogCommits.new(@github, @path, base, @commit)

    def matched(later, commit)
      EntriesSince.new(later, EntryTrail.new(self, ChangelogEdits.new(@github, @path, @commit, commit)))
    end

    def since(earlier) = earlier.matched(changes, @commit)

    def released?(version) = changelog.released?(version)

    def to_s = "#{@path} at #{@commit[0, 7]}"

    private

    def changelog = @changelog ||= read

    def read
      text = @github.file(@path, @commit)
      text ? Changelog.new(text) : NoChangelog.new
    end
  end
end
