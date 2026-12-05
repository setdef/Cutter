# frozen_string_literal: true

require "English"
require_relative "branch_commit"
require_relative "commit_tries"
require_relative "version_write"

module Cutter
  class VersionChange
    # What #write returns when a later commit changed every project's files.
    UNCHANGED = :unchanged

    def initialize(checkout, writes)
      @checkout = checkout
      @writes = writes
      @written = []
    end

    def write
      @written = @writes.filter_map { it.write(@checkout) }
      UNCHANGED if @written.empty?
    rescue Unwritable
      $ERROR_INFO.to_s
    end

    def tried(push) = CommitTries.new(BranchCommit.new(checkout: @checkout, change: self, message: self, push:)).result

    def source = "the version-files setting"

    def to_s = "chore: write #{tags} into the version files"

    def tags = @written.map(&:tag).join(", ")
  end
end
