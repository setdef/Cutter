# frozen_string_literal: true

require "test_helper"
require "support/artifact_folder"
require "cutter/checksums"

class ChecksumsTest < Minitest::Test
  def test_lists_each_file_as_sha256sum_does_sorted_by_name
    ArtifactFolder.open("b" => "abc", "a" => "") do |folder|
      assets = { "b.gem" => File.join(folder, "b"), "a.gem" => File.join(folder, "a") }

      assert_equal "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855  a.gem\n" \
                   "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad  b.gem\n",
                   Cutter::Checksums.new(assets).to_s
    end
  end
end
