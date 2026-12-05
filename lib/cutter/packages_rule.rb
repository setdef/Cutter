# frozen_string_literal: true

require_relative "package_list"

module Cutter
  module PackagesRule
    def self.call(value, path)
      return path.problem("is not a list") unless value.is_a?(Array)

      PackageList.new(value, path).problem
    end
  end
end
