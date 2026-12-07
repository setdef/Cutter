# frozen_string_literal: true

require_relative "pin_form"
require_relative "release_number"
require_relative "stale_note"

class PinnedRelease
  COMMIT = /\A[0-9a-f]{40}\z/
  # `setdef/Cutter/.github/workflows/release.yml@SHA # v0.2.0`, as every
  # example in the pages writes a call to Cutter.
  CALL = PinForm.new(%r{setdef/Cutter/\S+@\h{40} # v\d+\.\d+\.\d+}, /\h{40} # v\d+\.\d+\.\d+\z/) do |release|
    "#{release.commit} # v#{release.version}"
  end
  # The commands "Pinning Cutter" gives to find a release's commit.
  COMMAND = PinForm.new(/git rev-parse '?v\d+\.\d+\.\d+/, /\d+\.\d+\.\d+\z/, &:version)

  # A sentence that says a part is not in the releases up to one. A release
  # above that one has the part.
  NOTE = StaleNote.new

  # @dynamic commit
  attr_reader :commit

  def initialize(version, commit)
    @number = ReleaseNumber.new(version)
    @commit = commit
    return if COMMIT.match?(commit)

    raise ArgumentError, "a commit is 40 lowercase hexadecimal digits, not #{commit.inspect}"
  end

  def raise_in(text)
    raised = [CALL, COMMAND].reduce(text) { |written, form| form.raise_in(written, self) }
    NOTE.drop_in(raised, self)
  end

  def newer_than?(version) = @number.newer_than?(version)

  def version = @number.to_s
end
