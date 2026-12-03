# frozen_string_literal: true

require "digest"

module Cutter
  class Checksums
    # What Cutter calls the file it writes.
    NAME = "SHA256SUMS"

    # sha256sum writes a name with a newline or a backslash in a form of its
    # own, which these lines don't.
    UNLISTABLE = /[\n\\]/

    def initialize(assets)
      @assets = assets
    end

    def unlistable = @assets.keys.find { |name| name.match?(UNLISTABLE) }

    def file = @assets.empty? ? {} : { NAME => to_s }

    def to_s
      # Two spaces between the digest and the name is sha256sum's text mode,
      # so that `sha256sum --check SHA256SUMS` reads the file.
      @assets.sort.map { |name, path| "#{Digest::SHA256.file(path).hexdigest}  #{name}\n" }.join
    end
  end
end
