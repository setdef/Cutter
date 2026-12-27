# frozen_string_literal: true

require_relative "branch_commit"
require_relative "commit_tries"

module Cutter
  class BranchWriting
    def initialize(checkout, tag, change, message)
      @checkout = checkout
      @tag = tag
      @tries = CommitTries.new(BranchCommit.new(checkout:, change:, message:))
    end

    def pushed? = @tries.last == BranchCommit::PUSHED

    def branch = @checkout.branch

    def commit = @checkout.tip

    private

    # @dynamic tag, tries
    attr_reader :tag, :tries

    def short = commit[0, 7]
  end
end
