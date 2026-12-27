# frozen_string_literal: true

require "test_helper"

class InstallUvPinTest < Minitest::Test
  MISE = File.read(File.expand_path("../../mise.toml", __dir__)).freeze
  PIN = /^uv-linux-x64 = \{ url = "(?<url>[^"]+)", checksum = "sha256:\h{64}" \}$/
  URL = %r{\Ahttps://github\.com/astral-sh/uv/releases/download/[\d.]+/uv-x86_64-unknown-linux-gnu\.tar\.gz\z}
  SCRIPT = File.read(File.expand_path("../../exe/install-uv", __dir__)).freeze

  def test_pins_a_release_of_uvs_by_its_digest_where_mise_installs_nothing
    assert_match URL, MISE.split("\n[_.pypi-job]\n").fetch(1)[PIN, :url]
  end

  def test_installs_the_archive_of_that_pin
    assert_includes SCRIPT, 'install-pinned" uv-linux-x64 uv'
  end
end
