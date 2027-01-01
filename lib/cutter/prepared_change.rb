# frozen_string_literal: true

require "English"
require_relative "branch_commit"
require_relative "called_releases"
require_relative "commit_tries"
require_relative "cutter_commit"
require_relative "maker_line"
require_relative "prepared"
require_relative "prepared_project"
require_relative "tip_file"

module Cutter
  class PreparedChange
    def initialize(story, workplace)
      @story = story
      @workplace = workplace
      @called = CalledReleases.new([])
    end

    def late = @called.late

    def push = CommitTries.new(BranchCommit.new(checkout: @workplace.checkout, change: self, message: self)).result

    def prepared = Prepared.new(@workplace.checkout.tip, tags, @story.branch)

    def write
      # Each try starts from what the branch's newest commit holds by then.
      checkout = @workplace.checkout
      tip = checkout.tip
      @story.hold(tip) || called(CalledReleases.new(@story.previews(tip)), checkout)
    rescue Unwritable
      $ERROR_INFO.to_s
    end

    def tags = projects.map(&:tag)

    def source = "the record-command"

    def to_s = "#{CutterCommit.release(tags)}\n\n#{MakerLine.write(@story.run)}\n"

    private

    def called(releases, checkout)
      @called = releases
      releases.hold(checkout) || projects.lazy.filter_map(&:write).first
    end

    def projects = @called.to_a.map { PreparedProject.new(@story, it, @workplace) }
  end
end
