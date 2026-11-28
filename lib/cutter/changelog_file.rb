# frozen_string_literal: true

require_relative "changelog"
require_relative "no_changelog"

module Cutter
  class ChangelogFile
    def initialize(github, path, commit)
      @github = github
      @path = path
      @commit = commit
    end

    def at(commit) = ChangelogFile.new(@github, @path, commit)

    def problem
      found = changelog.problem
      "#{self} #{found}" if found
    end

    def changes = changelog.changes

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
