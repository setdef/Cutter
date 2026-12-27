# frozen_string_literal: true

module Cutter
  module WinGet
    module ByHand
      # A file for Windows whose manifest states what only the file or its maker
      # shows, such as a product code, or how to install it with no question.
      FORM = /\.(?:msi|msix|msixbundle|appx|appxbundle|exe)\z/i
      STEPS = "propose each version by hand, as https://github.com/setdef/Cutter/blob/trunk/docs/how-to/" \
              "publish-to-winget.md#propose-a-version-by-hand shows"
      TAKEN = "Cutter takes a .zip, or a setup program that NSIS or Inno Setup made, alone"

      def self.of(names)
        found = names.grep(FORM)
        "the release has #{found.join(', ')}, and #{TAKEN}: #{STEPS}" if found.any?
      end
    end
  end
end
