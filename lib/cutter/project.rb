# frozen_string_literal: true

require_relative "changelog_file"
require_relative "full_tags"
require_relative "history"
require_relative "known_versions"
require_relative "prerelease_news"
require_relative "project_files"
require_relative "tag"
require_relative "tag_form"

module Cutter
  class Project
    def initialize(changelog, version_files = ProjectFiles.new, form = TagForm.new)
      @changelog = changelog
      @version_files = version_files
      @form = form
    end

    # @dynamic changelog
    attr_reader :changelog

    def declared_files = @version_files.declared

    def entries = @version_files.entries

    def unlisted? = @version_files.none?

    def version_files_steps(_index) = ["version-files"]

    def files_at(github, news, tag)
      @version_files.under(folder).at(KnownVersions.new(@version_files.through(github), self, news, tag&.version))
    end

    def tag(name) = Tag.new(name, prefix, @form)

    def tag_of(version) = tag("#{@form.lead(prefix)}#{version}")

    def news_at(github, commit, tag = nil)
      changelog = ChangelogFile.new(github, @changelog, commit)
      full = NewChanges.new(changelog, History.new(github, commit, FullTags.new(github, self)))
      # A person's tag of a version without a prerelease part, such as
      # v2.0.0, is released against the releases without one alone, as
      # without the setting, whatever pre-release came before it.
      return full if !@form.prereleases? || (tag && !tag.prerelease?)

      tags = ProjectTags.new(github, self)
      PrereleaseNews.new(changelog, History.new(github, commit, tags), full, tags)
    end

    def name = nil

    def variables = { "CUTTER_CHANGELOG" => changelog }

    def line_prefix = prefix

    def line_version(branch)
      line = branch.delete_prefix(prefix)
      return unless branch.start_with?(prefix) && Version::RELEASE_BRANCH.match?(line)

      Version.parse("#{line.delete_prefix('release/')}.0")
    end

    private

    # @dynamic form
    attr_reader :form

    def prefix = ""

    def folder = ""
  end
end
