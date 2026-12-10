# frozen_string_literal: true

require "test_helper"
require "support/kind_files"

class VersionSpellingReadTest < Minitest::Test
  def test_reads_a_pre_release_back_in_its_kinds_spelling
    readings = { "version.rb" => "2.0.0.pre.beta.1", "pyproject.toml" => "2.0.0b1", "Cargo.toml" => "2.0.0-beta.1" }
               .map { |kind, text| KindFiles.reading(kind, text) }

    assert_equal [KindFiles::BETA] * 3, readings
  end

  def test_says_a_file_states_the_version_only_in_its_kinds_spelling
    file = KindFiles.of("version.rb").first

    assert_equal([true, false],
                 %w[2.0.0.pre.beta.1 2.0.0-beta.1].map { file.states?("VERSION = \"#{it}\"\n", KindFiles::BETA) })
  end

  def test_reads_no_pre_release_cutter_doesnt_make
    assert_nil KindFiles.reading("Cargo.toml", "1.0.0-rc.1")
  end
end
