# frozen_string_literal: true

require_relative "key_path"

module Cutter
  class WinGetEntries
    ACCOUNTLESS = "has no account to propose the package from: give it once, as the account of a winget mapping " \
                  "beside packages"
    TWICE = "is another package's identifier too, and WinGet has one app for each"

    def initialize(packages)
      @names = packages.each_index.to_h { [it, packages.fetch(it).dig("winget", "package")] }.compact
    end

    def accountless = places.first&.problem(ACCOUNTLESS)

    def twice = again&.then { places.fetch(it).key("package").problem(TWICE) }

    private

    def places = @names.keys.map { KeyPath.new.key("packages").index(it).key("winget") }

    def again
      # Windows takes the folders of two names that differ in case for one.
      names = @names.values.map(&:downcase)
      names.each_index.find { names.index(names.fetch(it)) != it }
    end
  end
end
