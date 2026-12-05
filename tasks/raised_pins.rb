# frozen_string_literal: true

require_relative "../lib/cutter/branch_commit"
require_relative "../lib/cutter/commit_tries"
require_relative "example_pins"

class RaisedPins
  UNCHANGED = :unchanged

  def initialize(checkout, version, commit)
    @checkout = checkout
    @version = version
    @commit = commit
  end

  def write = (UNCHANGED if ExamplePins.new(@checkout.folder).raise_to(@version, @commit).empty?)

  def tried = Cutter::CommitTries.new(Cutter::BranchCommit.new(checkout: @checkout, change: self, message: self)).result

  def source = "the pins"

  def to_s = "docs: raise the pins to v#{@version}"
end
