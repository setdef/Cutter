# frozen_string_literal: true

require "digest"

class CannedFiles
  def self.blob(text) = Digest::SHA1.hexdigest("blob #{text.bytesize}\0#{text}".b)

  def self.entry(path, text) = { path:, mode: "100644", type: "blob", sha: blob(text) }

  def initialize(stand_in, repository)
    @stand_in = stand_in
    @repository = repository
  end

  def hold(files)
    files.each { |(path, sha), text| @stand_in.raw("GET #{@repository}/contents/#{path}?ref=#{sha}", text) }
    # Each commit's tree holds the files the repository holds there.
    files.group_by { |(_, sha), _| sha }.each { |sha, held| tree(sha, held) }
  end

  private

  def tree(sha, held)
    entries = held.map { |(path, _), text| CannedFiles.entry(path, text) }
    @stand_in.on("GET #{@repository}/git/trees/#{sha}?recursive=1", { sha:, tree: entries, truncated: false })
  end
end
