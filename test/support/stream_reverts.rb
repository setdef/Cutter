# frozen_string_literal: true

# The commits that a message names, by their numbers counting from 0, with the
# line that names each, where `%s` stands for the SHA.
StreamReverts = Data.define(:numbers, :line) do
  def to_s(shas) = numbers.map { format(line, shas.fetch(it)) }.join("\n")
end
