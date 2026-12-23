# frozen_string_literal: true

require_relative "../lib/cutter/build_cop/commit"
require_relative "record_commit"

class LoggedCommit
  FORMAT = "--format=%H%x00%P%x00%an%x00%ce%x00%B"

  def self.read(history, revision)
    fields = history.run("log", "-1", FORMAT, revision).chomp.split("\0", 5)
    new(fields.fetch(0), fields.fetch(1).split.first, fields.fetch(2), fields.fetch(3), fields.fetch(4))
  end

  def initialize(sha, parent, author, email, message)
    @sha = sha
    @parent = parent
    @message = message
    @record = RecordCommit.new(author, email, subject)
  end

  # @dynamic sha, parent
  attr_reader :sha, :parent

  def short = @sha[0, 7].to_s

  def label = "#{short} (#{subject})"

  def onto = "#{@sha}^"

  def recorded = @record.version

  def reverted = @message.scan(Cutter::BuildCop::Commit::REVERTED).flatten

  private

  def subject = @message.lines.first.to_s.chomp
end
