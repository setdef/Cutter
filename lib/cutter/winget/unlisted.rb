# frozen_string_literal: true

require_relative "unready"

module Cutter
  module WinGet
    class Unlisted
      UNSET = ".config/cutter.yml says of no package which one it is on WinGet, and from which account Cutter " \
              "proposes it: give it a winget mapping"

      def make(_candidate) = raise(Unready, UNSET)

      def show(candidate) = make(candidate)
    end
  end
end
