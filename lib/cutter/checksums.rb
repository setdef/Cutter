# frozen_string_literal: true

require "digest"

module Cutter
  class Checksums
    def initialize(assets)
      @assets = assets
    end

    def to_s
      # Two spaces between the digest and the name is sha256sum's text mode,
      # so that `sha256sum --check SHA256SUMS` reads the file.
      @assets.sort.map { |name, path| "#{Digest::SHA256.file(path).hexdigest}  #{name}\n" }.join
    end
  end
end
