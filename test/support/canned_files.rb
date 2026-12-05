# frozen_string_literal: true

class CannedFiles
  def initialize(stand_in, repository)
    @stand_in = stand_in
    @repository = repository
  end

  def hold(files)
    files.each { |(path, sha), text| @stand_in.raw("GET #{@repository}/contents/#{path}?ref=#{sha}", text) }
    # Each commit's tree holds the files the repository holds there.
    files.keys.group_by(&:last).each { |sha, held| tree(sha, held.map(&:first)) }
  end

  private

  def tree(sha, paths)
    @stand_in.on("GET #{@repository}/git/trees/#{sha}?recursive=1",
                 { sha:, tree: paths.map { { path: it, type: "blob" } }, truncated: false })
  end
end
