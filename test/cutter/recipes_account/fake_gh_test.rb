# frozen_string_literal: true

require "test_helper"
require "tmpdir"
require "support/fake_gh"

class FakeGhTest < Minitest::Test
  def test_stands_in_for_gh_with_a_file_windows_can_run
    Dir.mktmpdir do |folder|
      programs = [true, false].map { File.basename(FakeGh.new(folder, windows: it).program) }

      assert_equal %w[gh.cmd gh], programs
    end
  end
end
