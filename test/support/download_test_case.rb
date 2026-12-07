# frozen_string_literal: true

require "cutter/github/published_files"
require "cutter/github/release_file"
require "support/client_test_case"

class DownloadTestCase < ClientTestCase
  ASSET = "#{REPO}/releases/assets/12".freeze

  private

  def bytes
    file = Cutter::GitHub::ReleaseFile.new("invoice-1.2.0.gem", "#{stand_in.url}#{ASSET}", nil)
    Cutter::GitHub::PublishedFiles.new(connection, "acme/invoice").bytes(file)
  end

  def refusal = assert_raises(Cutter::GitHub::Error) { bytes }.message
end
