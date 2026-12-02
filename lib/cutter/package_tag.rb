# frozen_string_literal: true

require_relative "tag"

module Cutter
  class PackageTag < Tag
    def release_branch = nil

    def off_branch
      "not on trunk, and Cutter releases a package's tag from trunk alone, not from a release/X.Y branch"
    end

    def uncalled(news, called) = "#{news} calls for #{form}#{called}, not #{self}"
  end
end
