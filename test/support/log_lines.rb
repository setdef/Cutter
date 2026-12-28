# frozen_string_literal: true

require "cutter/deprecations"

module LogLines
  # The notice of a run that gave an input a value other than its default.
  # The environments of these tests give the title input and turn
  # release-without-tag off, as the tests need, so each run says first that
  # the inputs are deprecated. ReleaseCommandDeprecationTest reads that
  # notice with .whole; the other tests read what is left.
  INPUTS_NOTICE = "::notice::#{Cutter::Deprecations::INPUTS}\n".freeze

  def self.whole(log) = log.lines.grep(/\A::/).join

  def self.annotations(log) = whole(log).delete_prefix(INPUTS_NOTICE)
end
