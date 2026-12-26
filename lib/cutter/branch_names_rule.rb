# frozen_string_literal: true

require_relative "branch_name"
require_relative "branch_names"
require_relative "key_path"

module Cutter
  class BranchNamesRule
    # git keeps a branch as a file, and the parts of its name before the last
    # as folders, so neither of two branches can be a folder of the other.
    NESTED = "can't be a branch beside %<other>s's, since git keeps no branch under another branch's name"
    SAME = "is %<other>s's name too, and one branch can't be both; %<other>s is called %<other>s when the file has " \
           "no such key"
    LINES = "is a folder of a package's release branches, such as invoice/release/1.0, and git keeps no branch " \
            "under another branch's name"

    def initialize(document)
      @names = BranchNames.read(document).to_h
      # The key a person wrote, where the other may have its default.
      @key, @other = document.key?("stable") ? %w[stable trunk] : %w[trunk stable]
      @lines = document["packages"].to_a.map { BranchName.new("#{it.fetch('prefix')}release/") }
    end

    def problem = beside_each_other || beside_lines

    private

    def beside_each_other
      name = @names.fetch(@key)
      other = @names.fetch(@other)
      return told(@key, SAME) if name == other

      nested = BranchName.new(name).under?(other) || BranchName.new(other).under?(name)
      told(@key, NESTED) if nested
    end

    def beside_lines
      key, = @names.find { |_, name| @lines.any? { it.under?(name) } }
      told(key, LINES) if key
    end

    def told(key, words) = KeyPath.new.key(key).problem(format(words, other: @other))
  end
end
