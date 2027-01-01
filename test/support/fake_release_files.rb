# frozen_string_literal: true

require "digest"
require "cutter/github/error"
require "cutter/github/release_file"

class FakeReleaseFiles
  def initialize(releases, published_at: Time.now)
    # The published releases of a fake GitHub, by tag, each a map of its
    # files' names to their bytes, with GitHub's digest of each; a release
    # that is an Error raises it.
    @releases = releases
    @published_at = published_at
  end

  def published_at(_tag) = @published_at

  def of(tag)
    files = @releases[tag]
    raise files if files.is_a?(Cutter::GitHub::Error)

    files&.map { |name, bytes| Cutter::GitHub::ReleaseFile.new(name, name, "sha256:#{Digest::SHA256.hexdigest(bytes)}") }
  end

  def tags
    listed = @releases.fetch("", @releases.keys)
    raise listed if listed.is_a?(Cutter::GitHub::Error)

    listed
  end

  def bytes(file) = @releases.values.grep(Hash).reduce({}, :merge).fetch(file.url)
end
