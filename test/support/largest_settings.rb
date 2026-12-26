# frozen_string_literal: true

module LargestSettings
  def self.ending(settings)
    # A file of 512 KiB, the most Cutter reads, whose settings are its last
    # bytes, so that a reader of part of it finds none.
    "#{'#' * (524_287 - settings.bytesize)}\n#{settings}"
  end
end
