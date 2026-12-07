# frozen_string_literal: true

module Cutter
  module Toggles
    # 0.10.2 released each of these in a patch, though each changed what
    # callers relied on, so a 0.10 patch turns each off again, and a minor
    # release turns it on as a breaking change.
    @on = {
      # setdef/Cutter#106 and setdef/Cutter#118.
      found_version_files: false,
      # setdef/Cutter#116.
      untagged_packages: false
    }.freeze

    def self.on?(name) = @on.fetch(name)

    def self.with(*names)
      before = @on
      begin
        @on = before.to_h { |name, on| [name, on || names.include?(name)] }.freeze
        yield
      ensure
        @on = before
      end
    end
  end
end
