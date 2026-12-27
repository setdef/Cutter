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

  def push(files, message)
    checkout.fetch
    files.each { |path, text| checkout.put(path, text) }
    yield checkout
    commit(message)
  end

  def commit(message)
    checkout.stage
    checkout.commit(message)
    checkout.push
  end

  def tagged(name) = BareTrunk.git("--git-dir", trunk.url, "rev-parse", name).chomp

  def subjects = trunk.log.map { it.split(" <").first }

  def work = File.join(root, "work")
end
