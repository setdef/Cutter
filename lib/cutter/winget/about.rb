# frozen_string_literal: true

require_relative "unready"

module Cutter
  module WinGet
    class About
      # How many characters WinGet takes for the line about a package.
      DESCRIPTION = 3..256
      # GitHub's words for a license that it finds and can't name.
      UNNAMED = "NOASSERTION"

      def self.from(repository)
        new(repository.fetch("html_url"), repository["description"].to_s,
            repository.dig("license", "spdx_id").to_s.delete_prefix(UNNAMED))
      end

      def initialize(address, description, license)
        @address = address
        @description = description
        @license = license
      end

      def to_h = { "PackageUrl" => @address, "License" => license, "ShortDescription" => description }

      private

      def license
        raise Unready, "GitHub finds no license in #{@address}, and WinGet asks for one" if @license.empty?

        @license
      end

      def description
        return @description if DESCRIPTION.cover?(@description.size)

        raise Unready, "#{@address} has no description of 3 to 256 characters, which WinGet shows people"
      end
    end
  end
end
