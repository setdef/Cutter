# frozen_string_literal: true

# The arguments a script gave curl, none when it never ran curl.
CurlRequest = Data.define(:arguments) do
  def none? = arguments.empty?

  def url = arguments.last

  def options(*names) = names.map { arguments.fetch(arguments.index(it) + 1) }
end
