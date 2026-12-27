# frozen_string_literal: true

require "test_helper"
require "support/winget_files"

class WinGetAssetsTest < Minitest::Test
  def test_refuses_a_file_that_github_gives_no_digest_for
    assets = WinGetFiles.assets("invoice.zip", digest: nil)
    failure = assert_raises(Cutter::WinGet::Unready) { assets.entry("invoice.zip") }

    assert_equal "GitHub gives no SHA-256 for invoice.zip of v0.4.0", failure.message
  end
end
