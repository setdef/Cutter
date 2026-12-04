# frozen_string_literal: true

require_relative "../package_line"
require_relative "../packages"
require_relative "input_scalars"

module Cutter
  module CommandLine
    module InputValue
      class Patterns < Text
        def setting
          # The input's patterns, separated by spaces, are the file's list.
          value.to_s.split
        end
      end

      class PackageLines < Text
        def reason = super || Packages.read(value.to_s, "").problem&.then { "Cutter can't read its value: #{it}" }

        def setting
          # The input's lines, each a prefix and a changelog, are the file's
          # list of mappings.
          value.to_s.lines.map(&:strip).reject(&:empty?).map { PackageLine.read(it).package }
               .map { { "prefix" => it.prefix, "changelog" => it.changelog } }
        end
      end
    end
  end
end
