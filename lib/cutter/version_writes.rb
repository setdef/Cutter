# frozen_string_literal: true

require_relative "branch_failure"
require_relative "github/error"
require_relative "unread_write"
require_relative "version_write"

module Cutter
  module VersionWrites
    def self.needed(env, github, previews) = previews.select { unwritten?(it) }.filter_map { of(env, github, it) }

    def self.unwritten?(preview)
      # A version commit on the run's commit has the version already.
      tagged = preview.releasable
      tagged ? tagged.commit == preview.news.commit : false
    end

    def self.of(env, github, preview)
      tag = preview.tagged.tag
      read(preview, tag, preview.project.files_at(github, preview.news, tag)) { BranchFailure.from(env).caught }
    end

    def self.read(preview, tag, stated)
      write = VersionWrite.new(preview, tag, stated)
      write if write.needed?
    rescue GitHub::Error
      # A request that fails for one project's files holds back no other.
      UnreadWrite.new(preview, tag, stated, yield)
    end
  end
end
