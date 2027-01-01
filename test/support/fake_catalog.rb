# frozen_string_literal: true

class FakeCatalog
  # The names of the gems it was asked for.
  attr_reader :asked

  def initialize(files = {})
    # The files that a fake RubyGems.org lists, by gem, as
    # RubyGems::Catalog#files gives them; a gem that is an Error raises it.
    @files = files
    @asked = []
  end

  def files(gem)
    @asked << gem
    listed = @files[gem]
    raise listed if listed.is_a?(Exception)

    listed
  end
end
