# frozen_string_literal: true

require "test_helper"
require "digest"
require "cutter/github/release_file"

class GitHubReleaseFileTest < Minitest::Test
  DIGEST = "sha256:#{Digest::SHA256.hexdigest('gem bytes')}".freeze
  FILE = ->(name, digest = DIGEST) { Cutter::GitHub::ReleaseFile.new(name, "ASSET_URL", digest) }

  def test_reads_a_file_from_githubs_answer
    asset = { "name" => "invoice-1.2.0.gem", "url" => "ASSET_URL", "digest" => DIGEST }

    assert_equal(asset.values, Cutter::GitHub::ReleaseFile.from(asset).then { [it.name, it.url, it.digest] })
  end

  def test_tells_a_gem_from_another_file
    assert_equal([true, false], ["invoice-1.2.0.gem", "SHA256SUMS"].map { FILE.call(it).gem? })
  end

  def test_holds_the_bytes_whose_digest_github_gave
    assert FILE.call("invoice-1.2.0.gem").holds?("gem bytes")
  end

  def test_holds_no_other_bytes
    refute FILE.call("invoice-1.2.0.gem").holds?("other bytes")
  end

  def test_holds_no_bytes_when_github_gave_no_digest
    refute FILE.call("invoice-1.2.0.gem", nil).holds?("gem bytes")
  end
end
