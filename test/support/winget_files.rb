# frozen_string_literal: true

require "cutter/github/release_file"
require "cutter/winget/assets"

module WinGetFiles
  def self.assets(*names, tag: "v0.4.0", digest: "sha256:#{'ab' * 32}")
    Cutter::WinGet::Assets.new("acme/invoice", tag, names.map { Cutter::GitHub::ReleaseFile.new(it, "", digest) })
  end
end
