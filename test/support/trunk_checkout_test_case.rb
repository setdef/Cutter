# frozen_string_literal: true

require "stringio"
require "cutter/checkouts"
require "cutter/credentials"
require "support/clone_test_case"

class TrunkCheckoutTestCase < CloneTestCase
  private

  def checkout = @checkout ||= checkouts.call("trunk")

  def checkouts
    credentials = Cutter::Credentials.new("t", trunk.server_url)
    Cutter::Checkouts.new(url: trunk.url, folder: work.tap { Dir.mkdir(it) }, credentials:, log: StringIO.new)
  end

  def work = File.join(root, "work")
end
