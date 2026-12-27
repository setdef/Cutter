# frozen_string_literal: true

require "English"
require_relative "branch_commit"
require_relative "commit_tries"
require_relative "cutter_commit"
require_relative "version_write"

module Cutter
  class VersionChange
    # The result for a project whose files a later commit changed.
    UNCHANGED = :unchanged
    # The result when nothing was written, for a project whose files at the
    # tip state its version already.
    STATED = :stated

    def initialize(checkout, writes)
      @checkout = checkout
      @writes = writes
      @left = {}
    end

    def write
      # Each try starts from what the tip holds by then. A project whose file
      # can't be written there holds back no other.
      @left = @writes.to_h { [it, left_by(it)] }.compact
      written.empty? ? UNCHANGED : outdate
    end

    def results(push)
      tried = CommitTries.new(BranchCommit.new(checkout: @checkout, change: self, message: self, push:)).result
      @writes.group_by { @left.fetch(it, tried) }
    end

    def source = "the version-files setting"

    def to_s = CutterCommit.version(written.map(&:tag)).to_s

    private

    def written = @writes - @left.keys

    def outdate
      # The tip that stated a version is no tip once this commit is on it.
      @left.transform_values! { it == STATED ? UNCHANGED : it }
      nil
    end

    def left_by(write)
      return if write.write(@checkout)

      write.stated_at?(@checkout) ? STATED : UNCHANGED
    rescue Unwritable
      $ERROR_INFO.to_s
    end
  end
end
