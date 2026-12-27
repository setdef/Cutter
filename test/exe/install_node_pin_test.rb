# frozen_string_literal: true

require "test_helper"

class InstallNodePinTest < Minitest::Test
  MISE = File.read(File.expand_path("../../mise.toml", __dir__)).freeze
  PIN = /^node-linux-x64 = \{ url = "(?<url>[^"]+)", checksum = "sha256:\h{64}" \}$/
  URL = %r{\Ahttps://nodejs\.org/dist/(v[\d.]+)/node-\1-linux-x64\.tar\.xz\z}
  SCRIPT = File.read(File.expand_path("../../exe/install-node", __dir__)).freeze

  def test_pins_an_archive_of_nodejs_org_by_its_digest
    assert_match URL, MISE[PIN, :url]
  end

  def test_pins_it_where_mise_installs_nothing
    assert_match PIN, MISE.split("\n[_.npm-job]\n").fetch(1)
  end

  def test_installs_the_archive_of_that_pin
    assert_includes SCRIPT, 'install-pinned" node-linux-x64 node'
  end
end
