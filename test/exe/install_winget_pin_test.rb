# frozen_string_literal: true

require "test_helper"

class InstallWinGetPinTest < Minitest::Test
  PINS = File.read(File.expand_path("../../mise.toml", __dir__)).split("\n[_.winget-job]\n").fetch(1).freeze
  PIN = %r{^(\S+)\ =\ \{\ url\ =\ "https://github\.com/microsoft/winget-cli/releases/download/v([\d.]+)/[^/"]+",
           \ checksum\ =\ "sha256:\h{64}"\ \}$}x
  SCRIPT = File.read(File.expand_path("../../exe/install-winget", __dir__)).freeze

  def test_pins_the_files_of_one_release_by_their_digests_where_mise_installs_nothing
    names, versions = PINS.scan(PIN).transpose

    assert_equal [%w[winget-bundle winget-dependencies], 1], [names, versions.uniq.size]
  end

  def test_checks_both_files_before_it_unpacks_either
    checks, rest = SCRIPT.split(/^mkdir /, 2)

    assert_equal [%w[winget-bundle winget-dependencies], false],
                 [checks.scan(/download-pinned" (\S+)/).flatten, rest.include?("download-pinned")]
  end
end
