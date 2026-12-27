# frozen_string_literal: true

require "support/homebrew_tap"

class ScoopTrunk < HomebrewTap
  def variables = super.merge("CUTTER_BUCKET" => "", "CUTTER_PWSH" => pwsh, "CUTTER_SCOOP" => "scoop-folder")

  private

  def pwsh = program("pwsh", "puts '[]'\n")
end
