# frozen_string_literal: true

require_relative "package_list"

module Cutter
  module PackagesRule
    def self.call(value, path) = (value.is_a?(Array) ? PackageList.new(value, path).problem : "#{path} is not a list")
  end
end
