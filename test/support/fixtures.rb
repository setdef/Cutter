# frozen_string_literal: true

class Fixtures
  ROOT = File.expand_path("../fixtures", __dir__)

  def initialize(group)
    @directory = File.join(ROOT, group)
  end

  def path(name) = File.join(@directory, name)
end
