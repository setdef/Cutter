# frozen_string_literal: true

require_relative "blocked_version"
require_relative "branch_changelog"
require_relative "caller_repository"
require_relative "changelog"
require_relative "earlier_records"
require_relative "hold"
require_relative "project_release"
require_relative "tip_file"
require_relative "version"

module Cutter
  class PreparedProject
    def self.awaited(preview, checkout)
      # Only a person releases 1.0.0: they write its number and its heading,
      # and push its tag once the tests pass.
      news = preview.news
      return if news.previous&.version&.stable? || news.history.tagged(["1.0.0"]).any?

      project = preview.project
      return unless Changelog.new(checkout.read(project.changelog).to_s.scrub).released?(Version::STABLE)

      Hold.summary("1.0.0 waits for you to push the tag #{project.tag_of(Version::STABLE)}. Until then, Cutter " \
                   "releases nothing else.")
    end

    def initialize(story, preview, workplace)
      @story = story
      @preview = preview
      @workplace = workplace
      @release = ProjectRelease.new(preview.project, preview.tagged)
    end

    def tag = @release.tag

    def write
      record = self.record
      numbers || (dated(record) unless tag.prerelease?) || ran(record.command(@workplace.command))
    end

    private

    def numbers
      github = @story.github
      stand = BlockedVersion.new(tag, project.files_at(github, @preview.news, tag))
      stand.problem(checkout.tip) || stated(stand.stand.files)
    end

    def stated(files)
      TipFiles.new(checkout, files).write(Version.parse(tag.version.to_s))
      nil
    end

    def dated(record)
      result = BranchChangelog.new(checkout:, path: project.changelog, record:, log: $stderr).write
      # The one Symbol says that the heading is there already.
      result unless result.is_a?(Symbol)
    end

    def ran(command) = command.with(project.variables).problem(checkout.folder)

    def record
      github = @story.github
      url = CallerRepository.url(@story.env)
      made = @release.record(github, @workplace.date, url)
      # A branch cut from a tag of an earlier Cutter's lacks the headings of
      # the releases before.
      tag.branches.trunk == @story.branch ? made : made.on_line(EarlierRecords.new(github, @release, url))
    end

    def checkout = @workplace.checkout

    def project = @preview.project
  end
end
