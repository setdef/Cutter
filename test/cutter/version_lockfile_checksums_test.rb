# frozen_string_literal: true

require "test_helper"
require "cutter/version_file"
require "support/lockfile_texts"

class VersionLockfileChecksumsTest < Minitest::Test
  FILES = Cutter::VersionFile.declared({ "path" => "Gemfile.lock", "kind" => "Gemfile.lock", "name" => "invoice" })
  LOCKFILE = LockfileTexts::GEMFILE_LOCK.sub(/^CHECKSUMS.*\z/m, "")

  def test_reads_both_lines_of_a_lockfile_with_no_checksums_section_from_its_path_line
    assert_equal(%w[0.3.2 0.3.2], FILES.map { it.stated(LOCKFILE) })
  end

  def test_writes_the_path_line_of_a_lockfile_with_no_checksums_section
    written = FILES.reduce(LOCKFILE) { |text, file| file.written(text, "0.4.0") }

    assert_equal LOCKFILE.sub("invoice (0.3.2)", "invoice (0.4.0)"), written
  end

  def test_states_nothing_for_a_checksums_section_that_leaves_the_gem_out
    text = LockfileTexts::GEMFILE_LOCK.sub(/^  invoice .*\n/, "")

    assert_equal(["0.3.2", nil], FILES.map { it.stated(text) })
  end
end
