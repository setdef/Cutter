# frozen_string_literal: true

require "test_helper"
require "tmpdir"
require "support/winget_scripts"

class WinGetScriptsTest < Minitest::Test
  def test_stands_in_for_tar_with_a_file_windows_can_run
    Dir.mktmpdir do |folder|
      tars = [true, false].map { WinGetScripts.new(folder, windows: it).variables.fetch("CUTTER_TAR") }

      assert_equal [File.join(folder, "zipped.cmd"), File.join(folder, "zipped")], tars
    end
  end
end
