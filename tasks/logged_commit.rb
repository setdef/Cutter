# frozen_string_literal: true

require_relative "record_commit"

class LoggedCommit
  FORMAT = "--format=%H%x00%P%x00%an%x00%s"

  def self.read(history, revision)
    fields = history.run("log", "-1", FORMAT, revision).chomp.split("\0", 4)
    new(fields.fetch(0), fields.fetch(1).split.first, fields.fetch(2), fields.fetch(3))
  end

  def initialize(sha, parent, author, subject)
    @sha = sha
    @parent = parent
    @author = author
    @subject = subject
  end

  # @dynamic sha, parent
  attr_reader :sha, :parent

  def short = @sha[0, 7].to_s

  def label = "#{short} (#{@subject})"

  def recorded = RecordCommit.new(@author, @subject).version
end
