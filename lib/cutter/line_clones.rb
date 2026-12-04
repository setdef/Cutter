# frozen_string_literal: true

require "tmpdir"
require_relative "carried_commit"
require_relative "checkout"
require_relative "cherry_pick"
require_relative "git"
require_relative "line_clone"
require_relative "remote"

module Cutter
  class LineClones
    def initialize(folder, url:, credentials:, log:)
      @folder = folder
      @url = url
      @credentials = credentials
      @log = log
    end

    def of(line, changelog)
      # Each line's clone has a folder of its own, since each fetch leaves
      # out what that line holds.
      folder = Dir.mktmpdir("line", @folder)
      git = Git.new(folder, @log)
      remote = Remote.new(url: @url, branch: line.branch, from: line.ref, credentials: @credentials, log: @log)
      commit = CarriedCommit.new(git, Checkout.new(git, folder, remote), changelog)
      LineClone.new(git, remote, changelog, CherryPick.new(git, commit, changelog))
    end
  end
end
