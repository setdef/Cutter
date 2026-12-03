# frozen_string_literal: true

require "test_helper"
require "support/artifact_folder"
require "cutter/checksums"

class ChecksumsTest < Minitest::Test
  def test_makes_a_file_named_sha256sums_of_its_lines
    ArtifactFolder.open("a" => "") do |folder|
      file = { "SHA256SUMS" => "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855  a.gem\n" }

      assert_equal file, Cutter::Checksums.new("a.gem" => File.join(folder, "a")).file
    end
  end

  def test_makes_no_file_for_no_files
    assert_empty Cutter::Checksums.new({}).file
  end

  def test_lists_each_file_as_sha256sum_does_sorted_by_name
    ArtifactFolder.open("b" => "abc", "a" => "") do |folder|
      assets = { "b.gem" => File.join(folder, "b"), "a.gem" => File.join(folder, "a") }

      assert_equal "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855  a.gem\n" \
                   "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad  b.gem\n",
                   Cutter::Checksums.new(assets).to_s
    end
  end
end
