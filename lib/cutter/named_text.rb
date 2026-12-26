# frozen_string_literal: true

require_relative "package_name"

module Cutter
  class NamedText
    # A character that, beside a name, makes it part of another's, as in
    # `pdf-invoice` for `invoice`.
    PART = /[\w-]/

    def initialize(template, name)
      @template = template
      @text = name.in(template)
    end

    def to_s = @text

    def whole?(line, start) = beside(start).none? { PART.match?(line.byteslice(it, 1).to_s) }

    private

    def beside(start)
      # The bytes of a line that would go on a name at either end of the text
      # that stands at `start`. The line's own start has none before it.
      name = PackageName::TEXT
      before = (start - 1 if @template.start_with?(name) && start.positive?)
      after = (start + @text.bytesize if @template.end_with?(name))
      [before, after].compact
    end
  end
end
