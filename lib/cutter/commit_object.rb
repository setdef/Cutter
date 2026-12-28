# frozen_string_literal: true

require_relative "cutter_commit"

module Cutter
  class CommitObject
    def initialize(sha, message, parents)
      @sha = sha
      @message = message
      @parents = parents
    end

    def cutter = CutterCommit.new(@message.lines.first.to_s.chomp)

    def claimed? = cutter.written_by_cutter?

    def parent = (@parents.first if @parents.one?)

    def version_base = (parent if cutter.written_tags)

    def parents_problem = "it has #{@parents.size} parents, where a commit Cutter writes has one"
  end
end
