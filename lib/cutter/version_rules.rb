# frozen_string_literal: true

require_relative "version"

module Cutter
  module VersionRules
    # Semantic Versioning lets a 0.y.z version change anything, so before
    # 1.0.0 each change raises the number one place lower than it would after.
    BEFORE_STABLE = { major: :minor, minor: :patch, patch: :patch }.freeze

    def self.after(previous, change)
      return Version::FIRST unless previous

      case previous.stable? ? change : BEFORE_STABLE.fetch(change)
      when :major then previous.next_major
      when :minor then previous.next_minor
      else previous.next_patch
      end
    end
  end
end
