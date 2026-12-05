# frozen_string_literal: true

require_relative "series"
require_relative "version_file"

module Cutter
  class DeclarationShape
    # A declaration's own line, in place of a kind's.
    OWN = %w[before after below].freeze
    # The kinds whose lines name the package, which a declaration names.
    NAMED = VersionFile::KINDS.select { |_kind, lines| lines.named? }.keys.freeze

    def initialize(declaration, path)
      @declaration = declaration
      @path = path
    end

    def problem = mixed || lacking || unnamed || misnamed

    private

    def mixed
      own = OWN.select { given?(it) }
      @path.problem("has a kind and its own #{Series.new(own)}: give one or the other") if kind && !own.empty?
    end

    def lacking
      missing = OWN.take(2).reject { given?(it) }
      @path.problem("has no kind, and no #{Series.new(missing)}") unless kind || missing.empty?
    end

    def unnamed
      @path.problem("has the kind #{kind} and no name: give the name of the package it locks") if
        named? && !given?("name")
    end

    def misnamed
      @path.key("name").problem("is for a kind whose lines name the package: #{Series.new(NAMED, 'or')}") if
        given?("name") && !named?
    end

    def kind = @declaration["kind"]

    def named? = NAMED.include?(kind)

    def given?(key) = @declaration.key?(key)
  end
end
