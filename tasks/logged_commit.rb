# frozen_string_literal: true

require_relative "../lib/cutter/build_cop/commit"
require_relative "record_commit"

class LoggedCommit
  FORMAT = "--format=%H%x00%P%x00%an%x00%B"

  def self.read(history, revision)
    fields = history.run("log", "-1", FORMAT, revision).chomp.split("\0", 4)
    new(fields.fetch(0), fields.fetch(1).split.first, fields.fetch(2), fields.fetch(3))
  end

  def initialize(sha, parent, author, message)
    @sha = sha
    @parent = parent
    @author = author
    @message = message
  end

  # @dynamic sha, parent
  attr_reader :sha, :parent

  def short = @sha[0, 7].to_s

  def label = "#{short} (#{subject})"

  def recorded = RecordCommit.new(@author, subject).version

  def reverted = @message.scan(Cutter::BuildCop::Commit::REVERTED).flatten

  private

  def subject = @message.lines.first.to_s.chomp
end
