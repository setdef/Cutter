# frozen_string_literal: true

require "cutter/tag"
require "cutter/tagged"
require "cutter/version_authors"
require "support/clone_test_case"

class PastTestCase < CloneTestCase
  # A trunk whose last release, v0.3.2, has a file that states it.
  FILE = "lib/invoice.rb"
  BOT = Cutter::VersionAuthors::EMAIL
  WRITES = "chore: write v0.5.0 into the version files"

  def setup
    super
    trunk.push({ FILE => %(V = "0.3.2"\n) }, "feat: state the version")
    trunk.tag("v0.3.2")
    @release = tip
  end

  private

  def write(version, path = FILE) = trunk.push_as(BOT, { path => %(V = "#{version}"\n) }, WRITES)

  def past
    @past ||= checkout.past(Cutter::Tagged.new(Cutter::Tag.new("v0.3.2"), @release), tip)
  end

  def authors = Cutter::VersionAuthors.new(past)
end
