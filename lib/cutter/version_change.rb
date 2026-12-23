# frozen_string_literal: true

require "English"
require_relative "branch_commit"
require_relative "commit_tries"
require_relative "cutter_commit"
require_relative "version_write"

module Cutter
  class VersionChange
    # What #write returns when a later commit changed every project's files.
    UNCHANGED = :unchanged
    # What #write returns when it changed nothing because every file at the
    # tip states the version already.
    STATED = :stated

    def initialize(checkout, writes)
      @checkout = checkout
      @writes = writes
      @written = []
    end

    def write
      @written = @writes.filter_map { it.write(@checkout) }
      unwritten if @written.empty?
    rescue Unwritable
      $ERROR_INFO.to_s
    end

    def tried(push) = CommitTries.new(BranchCommit.new(checkout: @checkout, change: self, message: self, push:)).result

    def source = "the version-files setting"

    def to_s = CutterCommit.version(@written.map(&:tag)).to_s

    private

    def unwritten = @writes.all? { it.stated_at?(@checkout) } ? STATED : UNCHANGED
  end
end
