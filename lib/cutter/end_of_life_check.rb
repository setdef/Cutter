# frozen_string_literal: true

require "date"
require_relative "tag_prefix"

module Cutter
  module EndOfLifeCheck
    # A line's branch: a tag prefix, or none, then `release/` and a minor
    # version from 1.0 on, with no leading zero, as a tag's numbers have
    # none. The setting names a line by its branch, not by a bare version,
    # since YAML reads a plain 1.0 as a float, and 1.10 as the number 1.1.
    BRANCH = %r{\A(?<prefix>.*)release/[1-9]\d*\.(?:0|[1-9]\d*)\z}
    DATE = /\A(\d{4})-(\d{2})-(\d{2})\z/

    def self.call(value, path)
      return path.problem("is not a mapping") unless value.is_a?(Hash)
      return path.problem("has a key that is not a string") unless value.keys.all?(String)

      value.lazy.filter_map { |branch, date| line_end(branch, date, path.key(branch)) }.first
    end

    def self.line_end(branch, date, path)
      return path.problem("is not the branch of a release line, such as release/1.0 or invoice/release/1.0") unless
        branch?(branch)

      path.problem("is not a date written YYYY-MM-DD") unless date?(date)
    end

    def self.branch?(name)
      prefix = BRANCH.match(name)&.[](:prefix)
      !!prefix && (prefix.empty? || !TagPrefix.new(prefix).problem)
    end

    def self.date?(value)
      return false unless value.is_a?(String) && DATE.match?(value)

      year, month, day = value.split("-").map { Integer(it, 10) }
      Date.valid_date?(year.to_i, month.to_i, day.to_i)
    end
  end
end
