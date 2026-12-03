# frozen_string_literal: true

# Text as `git fast-import` reads it: its length in bytes, then the text.
StreamData = Data.define(:text) do
  def to_s = "data #{text.bytesize}\n#{text}"
end

# One commit: the changelog's text, or nil for no changelog, the subject,
# and the name of the author.
StreamCommit = Data.define(:changelog, :subject, :author) do
  def initialize(changelog:, subject: "docs: edit the changelog", author: "Kerrick Long") = super

  def to_stream(at)
    time = "#{1_700_000_000 + at} +0000"
    <<~STREAM
      commit refs/heads/main
      mark :#{at + 1}
      author #{author} <someone@example.test> #{time}
      committer Committer <someone@example.test> #{time}
      #{StreamData.new(subject)}
      #{files}
    STREAM
  end

  private

  def files = changelog ? "M 644 inline CHANGELOG.md\n#{StreamData.new(changelog.to_s)}" : "deleteall"
end

# The commits, in order, and the number of the one that origin/trunk has,
# counting from 0, or nil when the repository has no origin/trunk.
FastImportStream = Data.define(:commits, :trunk) do
  def to_s = [*commits.each_with_index.map { |commit, at| commit.to_stream(at) }, reset].join

  private

  def reset = trunk && "reset refs/remotes/origin/trunk\nfrom :#{trunk + 1}\n"
end
