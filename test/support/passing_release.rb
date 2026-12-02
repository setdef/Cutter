# frozen_string_literal: true

require "support/canned_release"

module PassingRelease
  def self.answer(canned, held)
    canned.tags_and_changelogs(held)
    canned.jobs([1, "test", "success"], [9, "release / release", nil])
    canned.publishing("invoice-0.4.0.gem", "SHA256SUMS")
  end
end
