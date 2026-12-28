# frozen_string_literal: true

require_relative "cutter_commit"

module Cutter
  class CommitObject
    def initialize(sha, message, parents)
      @sha = sha
      @message = message
      @parents = parents
    end

    def subject = @message.lines.first.to_s.chomp

    def cutter = CutterCommit.new(subject)

    def parent = (@parents.first if @parents.one?)

    def version_base = (parent if cutter.written_tags)
  end
end
