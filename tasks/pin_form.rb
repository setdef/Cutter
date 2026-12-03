# frozen_string_literal: true

class PinForm
  def initialize(found, tail, &replacement)
    @found = found
    @tail = tail
    @replacement = replacement
  end

  def raise_in(text, release) = text.gsub(@found) { raise_one(it, release) }

  private

  def raise_one(found, release)
    release.newer_than?(found.rpartition("v").last) ? found.sub(@tail, @replacement.call(release)) : found
  end
end
