# frozen_string_literal: true

require_relative "cutter_commit"
require_relative "version"

module Cutter
  class PastCommit
    def self.read(sha, object)
      # The object as git stores it, since git leaves out the parents of a
      # commit at the edge of a shallow fetch everywhere else.
      header, _, message = object.b.partition("\n\n")
      new(sha:, message:, parents: header.scan(/^parent (\h+)$/).flatten,
          email: header[/^author .*<([^>\n]*)>/, 1].to_s)
    end

    # @dynamic sha, parents, email
    attr_reader :sha, :parents, :email

    def initialize(sha:, message:, parents:, email:)
      @sha = sha
      @message = message
      @parents = parents
      @email = email
    end

    def tags = CutterCommit.new(@message.lines.first.to_s.chomp).written_tags.to_a

    def parent = @parents.first.to_s

    def versions = tags.map { Version.parse(it[/#{CutterCommit::VERSION_TEXT}\z/o].to_s) }
  end
end
