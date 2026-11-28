# frozen_string_literal: true

# Text in another encoding than UTF-8, as the bytes of a file are when Ruby
# reads them and takes them for UTF-8.
module OtherEncoding
  # "café", then a line ending, in ISO-8859-1, whose é is a byte that isn't
  # valid UTF-8.
  CAFE = "café\n".encode(Encoding::ISO_8859_1).force_encoding(Encoding::UTF_8)
end
