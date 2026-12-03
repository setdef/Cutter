# frozen_string_literal: true

# Text as `git fast-import` reads it: its length in bytes, then the text.
StreamData = Data.define(:text) do
  def to_s = "data #{text.bytesize}\n#{text}"
end

# One commit: the changelog's text, or nil for no changelog, the subject, the
# name of the author, and the number of the commit it names in its message,
# counting from 0, or nil when it names none, with the line that names it,
# where `%s` stands for the SHA.
StreamCommit = Data.define(:changelog, :subject, :author, :reverts, :naming) do
  def self.reverting(number, changelog) = new(changelog:, subject: "revert: docs: edit the changelog", reverts: number)

  def initialize(changelog:, subject: "docs: edit the changelog", author: "Kerrick Long", reverts: nil,
                 naming: "This reverts commit %s.")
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
      committer Committer <someone@example.test> #{time}
      #{StreamData.new(message(shas))}
      #{from}#{files}
    STREAM
  end

  private

  def message(shas) = reverts ? "#{subject}\n\n#{format(naming, shas.fetch(reverts))}\n" : subject

  def files = changelog ? "M 644 inline CHANGELOG.md\n#{StreamData.new(changelog.to_s)}" : "deleteall"
end

# A run of commits, which begins with the commit that has the number `first`,
# and the SHAs of the commits that came before it.
FastImportStream = Data.define(:commits, :first, :shas) do
  def to_s = commits.each_with_index.map { |commit, at| commit.to_stream(first + at, shas) }.join
end
