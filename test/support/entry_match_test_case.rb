# frozen_string_literal: true

require "cutter/changes"

class EntryMatchTestCase < Minitest::Test
  EXPORT = Cutter::Entry.new("Added", "`invoice export` writes a CSV file.")
  IMPORT = Cutter::Entry.new("Added", "`invoice import` reads a CSV file.")
  ROUNDS = Cutter::Entry.new("Changed", "`invoice total` rounds to cents.")
  VOIDS = Cutter::Entry.new("Fixed", "`invoice void` keeps the number.")
  SENDS = Cutter::Entry.new("Fixed", "`invoice send` retries.")

  def initialize(name)
    super
    @released = []
  end

  private

  def released(*entries) = @released = entries

  def judged(later)
    # The entries that are new, and those that reword a released one for
    # certain.
    match = Cutter::Changes.new(later).against(Cutter::Changes.new(@released))
    followed = match.replacements.reduce(@released) { |held, replacement| replacement.within(held) }
    [match.fresh.to_a, followed - @released]
  end
end
