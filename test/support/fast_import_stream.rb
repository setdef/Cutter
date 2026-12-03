# frozen_string_literal: true

# Text as `git fast-import` reads it: its length in bytes, then the text.
StreamData = Data.define(:text) do
  def to_s = "data #{text.bytesize}\n#{text}"
end

# The commits that a message names, by their numbers counting from 0, with the
# line that names each, where `%s` stands for the SHA.
StreamReverts = Data.define(:numbers, :line) do
  def to_s(shas) = numbers.map { format(line, shas.fetch(it)) }.join("\n")
end

# One commit: the changelog's text, or nil for no changelog, the subject, the
# name of the author, the committer's email, and the commits it names in its
# message, or nil when it names none.
StreamCommit = Data.define(:changelog, :subject, :author, :committer_email, :reverts) do
  def self.reverting(numbers, changelog, line: "This reverts commit %s.")
    new(changelog:, subject: "revert: docs: edit the changelog", reverts: StreamReverts.new(Array(numbers), line))
  end

  def initialize(changelog:, subject: "docs: edit the changelog", author: "Kerrick Long",
                 committer_email: "someone@example.test", reverts: nil)
    super
  end

  def to_stream(at, shas)
    # `at` is the commit's number, and `shas` the SHAs of the commits before
    # the run of commits that this one is in, which its message may name.
    time = "#{1_700_000_000 + at} +0000"
    from = "from refs/heads/main^0\n" if at == shas.size && at.positive?
    <<~STREAM
      commit refs/heads/main
      mark :#{at + 1}
      author #{author} <someone@example.test> #{time}
      committer Committer <#{committer_email}> #{time}
      #{StreamData.new(message(shas))}
      #{from}#{files}
    STREAM
  end

  private

  def message(shas) = reverts ? "#{subject}\n\n#{reverts.to_s(shas)}\n" : subject

  def files = changelog ? "M 644 inline CHANGELOG.md\n#{StreamData.new(changelog.to_s)}" : "deleteall"
end

# A run of commits, which begins with the commit that has the number `first`,
# and the SHAs of the commits that came before it.
FastImportStream = Data.define(:commits, :first, :shas) do
  def to_s = commits.each_with_index.map { |commit, at| commit.to_stream(first + at, shas) }.join
end
