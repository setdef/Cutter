# frozen_string_literal: true

require_relative "key_path"
require_relative "winget_entries"

module Cutter
  class WinGetRule
    BESIDE = "is beside packages, and one identifier can't be every package's: give each package's in the winget of " \
             "its entry"
    PATH = KeyPath.new.key("winget")

    def initialize(document)
      @settings = document.slice("winget").values
      @packages = document["packages"].to_a
    end

    def problem = @packages.empty? ? packageless : beside || entries

    private

    def packageless = (PATH.problem("has no package") unless @settings.all? { it.key?("package") })

    def beside = (PATH.key("package").problem(BESIDE) if @settings.any? { it.key?("package") })

    def entries
      entries = WinGetEntries.new(@packages)
      @settings.empty? ? entries.accountless : entries.twice
    end
  end
end
