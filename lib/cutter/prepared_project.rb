# frozen_string_literal: true

require_relative "branch_changelog"
require_relative "branch_record"
require_relative "numbered_files"
require_relative "project_release"

module Cutter
  class PreparedProject
    def initialize(story, preview, workplace)
      @story = story
      @preview = preview
      @workplace = workplace
      @release = ProjectRelease.new(preview.project, preview.tagged)
    end

    def tag = @release.tag

    def write
      record = BranchRecord.new(@story, @workplace.date).of(@release)
      numbers || (dated(record) unless tag.prerelease?) || ran(record.command(@workplace.command))
    end

    private

    def numbers = NumberedFiles.new(tag, @preview.stated(@story.github)).write(checkout)

    def dated(record) = BranchChangelog.new(checkout:, path: project.changelog, record:, log: $stderr).problem

    def ran(command) = command.with(project.variables).problem(checkout.folder)

    def checkout = @workplace.checkout

    def project = @preview.project
  end
end
